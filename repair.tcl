# Analyze all timing scenes supplied with this design.
set_thread_count 8
source $::env(MCMM_CONFIG)
source [file join $::env(PLATFORM_DIR) util liberty_suppressions.tcl]
source [file join $::env(PLATFORM_DIR) util libraries.tcl]
read_lef $::env(TECH_LEF)
foreach name {asap7sc7p5t_28_R_1x_220121a.lef asap7sc7p5t_28_L_1x_220121a.lef asap7sc7p5t_28_SL_1x_220121a.lef} {read_lef [file join $::env(PLATFORM_DIR) lef $name]}
set macros {}
foreach kind {ADDITIONAL_LEFS ADDITIONAL_LIBS} {
    if {[info exists ::env($kind)] && $::env($kind) ne ""} {
        foreach f [split $::env($kind) :] {
            if {$kind eq "ADDITIONAL_LEFS"} {read_lef $f} else {lappend macros $f}
        }
    }
}
foreach corner $mcmm_corners {foreach lib $corner_libs($corner) {read_liberty $lib}}
foreach lib $macros {read_liberty $lib}
read_def $::env(SIZED_DEF)
set scenes $mcmm_corners
if {[info exists mcmm_scenes]} {set scenes $mcmm_scenes}
foreach scene $scenes {
    set corner $scene
    if {[info exists scenario_corner($scene)]} {set corner $scenario_corner($scene)}
    read_sdc -mode $scenario_mode($scene) $scenario_sdc($scene)
    set_mode $scenario_mode($scene)
    foreach clk [all_clocks] {if {![get_property $clk is_virtual]} {set_propagated_clock $clk}}
    define_scene $scene -mode $scenario_mode($scene) -liberty [concat $corner_libs($corner) $macros]
}
set_scene TC
source $mcmm_rc_file
estimate_parasitics -placement
# Snapshot interacting paths before editing any net.
set holds [dict create]
foreach scene $scenes {
    foreach path [find_timing_paths -scenes $scene -path_delay min -group_path_count 1000000 -endpoint_path_count 1 -slack_max 0] {
        set pin [get_full_name [get_property $path endpoint]]
        set s [get_property $path slack]
        if {![dict exists $holds $pin] || $s<[dict get $holds $pin]} {dict set holds $pin $s}
    }
}
set setups [dict create]
foreach scene $scenes {
    foreach path [find_timing_paths -scenes $scene -path_delay max -group_path_count 1000000 -endpoint_path_count 1 -slack_max 400] {
        set pin [get_full_name [get_property $path endpoint]]
        if {![dict exists $holds $pin]} {continue}
        set s [get_property $path slack]
        if {![dict exists $setups $pin] || $s<[dict get $setups $pin]} {dict set setups $pin $s}
    }
}
set f [open $::env(OBS) w]
dict for {pin slack} $holds {
    set setup 400
    if {[dict exists $setups $pin]} {set setup [dict get $setups $pin]}
    puts $f "$pin\t$slack\t$setup"
}
close $f
exec python3 [file join $::env(ENTRY) plan.py] $::env(OBS) $::env(PLAN)
set block [ord::get_db_block]
set db [ord::get_db]
set master [$db findMaster BUFx2_ASAP7_75t_R]
if {$master eq "NULL"} {error "missing delay cell"}
set anchor [dict create]
foreach net [$block getNets] {
    if {[$net getSigType] ne "CLOCK"} {continue}
    foreach t [$net getITerms] {
        set inst [$t getInst]
        if {![dict exists $anchor $inst]} {dict set anchor $inst [$inst getPlacementStatus]; $inst setPlacementStatus FIRM}
    }
}
set changes 0
set file [open $::env(PLAN) r]
while {[gets $file row] >= 0} {
    lassign [split $row "\t"] pin count
    set pos [string last "/" $pin]
    if {$pos<0 || $count<1} {continue}
    set inst [$block findInst [string range $pin 0 $pos-1]]
    if {$inst eq "NULL"} {continue}
    set term [$inst findITerm [string range $pin $pos+1 end]]
    if {$term eq "NULL" || [[$term getMTerm] getIoType] ne "INPUT"} {continue}
    set net [$term getNet]
    if {$net eq "NULL" || [$net getSigType] ne "SIGNAL"} {continue}
    lassign [$inst getLocation] x y
    for {set i 0} {$i<$count} {incr i} {
        set name tc_hold_$changes
        if {[$block findInst $name] ne "NULL" || [$block findNet ${name}_n] ne "NULL"} {error "instance name collision"}
        set buf [odb::dbInst_create $block $master $name]
        $buf setLocation $x $y
        $buf setPlacementStatus PLACED
        set added [odb::dbNet_create $block ${name}_n]
        [$buf findITerm A] connect $net
        [$buf findITerm Y] connect $added
        set net $added
        incr changes
    }
    $term disconnect
    $term connect $net
}
close $file
puts "TIMING_PLAN violated_endpoints=[dict size $holds] inserted_cells=$changes"
if {$changes>0} {detailed_placement; check_placement -verbose}
dict for {inst status} $anchor {$inst setPlacementStatus $status}
write_def $::env(OUTPUT_DEF)
set physical {}
foreach lib [$db getLibs] {foreach m [$lib getMasters] {
    set signal 0
    foreach t [$m getMTerms] {if {[$t getSigType] ni {POWER GROUND}} {set signal 1;break}}
    if {!$signal} {lappend physical [$m getName]}
}}
write_verilog -remove_cells $physical $::env(OUTPUT_VERILOG)
