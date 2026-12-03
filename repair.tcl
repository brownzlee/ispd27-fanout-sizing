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
# Min/max timing paths that traverse the same cell are a coupled decision.
# Prioritize shared setup bottlenecks and keep cells on short hold paths untouched.
set block [ord::get_db_block]
set db [ord::get_db]
set protected [dict create]
foreach net [$block getNets] {
    if {[$net getSigType] eq "CLOCK"} {foreach t [$net getITerms] {dict set protected [[$t getInst] getName] 1}}
}
# Cache stable physical pin bindings across scenes. STA spellings may escape hierarchy
# separators differently from OpenDB. Top-level ports do not represent a sizing choice.
set bterm_type [[lindex [$block getBTerms] 0] getObjectType]
set path_budget [expr {min(8000,max(2400,int(0.07*[llength [$block getInsts]])))}]
set allswaps 0
for {set pass 0} {$pass < 2} {incr pass} {
set physical_inst [dict create]
set pressure [dict create]
set shortpath [dict create]
foreach scene $scenes {
    foreach delay {min max} {
        if {$delay eq "max" && [string match *_test $scene]} {continue}
        set budget [expr {$delay eq "max" ? $path_budget : 2400}]
        foreach path [find_timing_paths -scenes $scene -path_delay $delay -group_path_count $budget -endpoint_path_count 1 -slack_max 0] {
            set seen [dict create]
            foreach point [get_property $path points] {
                set pin [get_property $point pin]
                if {![dict exists $physical_inst $pin]} {
                    set obj [sta::sta_to_db_pin $pin]
                    set id ""
                    if {$obj ne "NULL" && [$obj getObjectType] ne $bterm_type} {
                        set id [[$obj getInst] getName]
                    }
                    dict set physical_inst $pin $id
                }
                set name [dict get $physical_inst $pin]
                if {$name eq ""} {continue}
                if {[dict exists $seen $name]} {continue}
                dict set seen $name 1
                if {$delay eq "min"} {dict set shortpath $name 1} else {dict incr pressure $name}
            }
        }
    }
}
set swaps 0
dict for {name visits} $pressure {
    if {[dict exists $protected $name]} {continue}
    if {[dict exists $shortpath $name] && $visits<3} {continue}
    set inst [$block findInst $name]
    if {$inst eq "NULL"} {continue}
    set old [[$inst getMaster] getName]
    if {![regexp {^(AND|OR|XOR|XNOR|NAND|NOR|MAJ|AO|OA|INV|BUF).*_ASAP7_75t_(R|L|SL)$} $old]} {continue}
    regsub {_(R|L|SL)$} $old "_" family
    set vt SL
    set new [$db findMaster $family$vt]
    if {$pass>0 && [regexp {^(.*)x([1-9][0-9]*)(_ASAP7_75t_)SL$} $old -> base strength suffix]} {
        set load 0
        foreach terminal [$inst getITerms] {
            if {[[$terminal getMTerm] getIoType] ne "OUTPUT"} {continue}
            set net [$terminal getNet]
            if {$net ne "NULL"} {set load [llength [$net getITerms]]}
        }
        if {$load>=3 || $visits>=4} {
            foreach size {2 3 4 5 6 8 10 12} {
                if {$size<=$strength || $size>2*$strength} {continue}
                set larger [$db findMaster ${base}x${size}${suffix}SL]
                if {$larger ne "NULL" && [$larger getHeight]==[[$inst getMaster] getHeight]} {
                    set new $larger
                    break
                }
            }
        }
    }
    if {$new eq "NULL" || $new eq [$inst getMaster]} {continue}
    if {[$inst swapMaster $new]} {incr swaps}
}
incr allswaps $swaps
puts "TIMING_POLICY pass=$pass observed_pins=[dict size $physical_inst] setup_limit=$path_budget candidate_cells=[dict size $pressure] swapped_critical_cells=$swaps"


}
# Snapshot interacting paths before editing any net.
set holds [dict create]
set physical_end [dict create]
foreach scene $scenes {
    foreach path [find_timing_paths -scenes $scene -path_delay min -group_path_count 1000000 -endpoint_path_count 1 -slack_max 0] {
        set endpoint [get_property $path endpoint]
        set pin [get_full_name $endpoint]
        set object [sta::sta_to_db_pin $endpoint]
        if {$object eq "NULL"} {set object [$block findBTerm $pin]}
        if {$object ne "NULL"} {dict set physical_end $pin $object}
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
set planned 0
set bterm_type [[lindex [$block getBTerms] 0] getObjectType]
set file [open $::env(PLAN) r]
while {[gets $file row] >= 0} {
    lassign [split $row "\t"] pin count
    incr planned
    if {$count<1 || ![dict exists $physical_end $pin]} {continue}
    set term [dict get $physical_end $pin]
    set net [$term getNet]
    if {$net eq "NULL" || [$net getSigType] ne "SIGNAL"} {continue}
    set output [expr {[$term getObjectType] == $bterm_type}]
    if {$output} {
        if {[$term getIoType] ne "OUTPUT" || [llength [$net getBTerms]]!=1} {continue}
        set drivers {}
        foreach wire [$net getITerms] {
            if {[[$wire getMTerm] getIoType] eq "OUTPUT"} {lappend drivers [$wire getInst]}
        }
        if {[llength $drivers]!=1} {continue}
        set inst [lindex $drivers 0]
        set oldnet $net
        set internal_name tc_output_${changes}_src
        if {[$block findNet $internal_name] ne "NULL"} {error "output net collision"}
        set net [odb::dbNet_create $block $internal_name]
        foreach wire [$oldnet getITerms] {$wire disconnect; $wire connect $net}
    } else {
        if {[[$term getMTerm] getIoType] ne "INPUT"} {continue}
        set inst [$term getInst]
    }
    lassign [$inst getLocation] x y
    for {set i 0} {$i<$count} {incr i} {
        set name tc_hold_$changes
        if {[$block findInst $name] ne "NULL" || [$block findNet ${name}_n] ne "NULL"} {error "instance name collision"}
        set buf [odb::dbInst_create $block $master $name]
        $buf setLocation $x $y
        $buf setPlacementStatus PLACED
        if {$output && $i==$count-1} {set added $oldnet} else {set added [odb::dbNet_create $block ${name}_n]}
        [$buf findITerm A] connect $net
        [$buf findITerm Y] connect $added
        set net $added
        incr changes
    }
    if {!$output} {$term disconnect; $term connect $net}
}
close $file
puts "TIMING_PLAN violated_endpoints=[dict size $holds] planned=$planned bound=[dict size $physical_end] inserted_cells=$changes"
if {$changes>0 || $allswaps>0} {
    set geometry $::env(OBS).geometry
    set f [open $geometry w]
    puts $f "w [$master getWidth] [$master getHeight]"
    foreach row [$block getRows] {
        lassign [$row getOrigin] x y
        puts $f "r $x $y [$row getSpacing] [$row getSiteCount] [[$row getSite] getHeight] [$row getOrient]"
    }
    foreach inst [$block getInsts] {
        if {[regexp {^tc_hold_([0-9]+)$} [$inst getName] -> ident]} {
            lassign [$inst getLocation] x y
            puts $f "n $ident $x $y"
        } else {
            set box [$inst getBBox]
            puts $f "b [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
        }
    }
    foreach obstruction [$block getBlockages] {
        set box [$obstruction getBBox]
        puts $f "b [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
    }
    close $f
    exec python3 [file join $::env(ENTRY) sites.py] $geometry $geometry.placements
    set f [open $geometry.placements r]
    set reserved 0
    while {[gets $f line]>=0} {
        lassign $line ident x y orient
        set inst [$block findInst tc_hold_$ident]
        $inst setOrient $orient
        $inst setLocation $x $y
        incr reserved
    }
    close $f
    puts "SITE_RESERVATIONS $reserved/$changes"
    detailed_placement
    check_placement -verbose
}
dict for {inst status} $anchor {$inst setPlacementStatus $status}
write_def $::env(OUTPUT_DEF)
set physical {}
foreach lib [$db getLibs] {foreach m [$lib getMasters] {
    set signal 0
    foreach t [$m getMTerms] {if {[$t getSigType] ni {POWER GROUND}} {set signal 1;break}}
    if {!$signal} {lappend physical [$m getName]}
}}
write_verilog -remove_cells $physical $::env(OUTPUT_VERILOG)
