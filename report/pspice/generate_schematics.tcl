# ==============================================================================
# Script: generate_schematics.tcl
# Muc dich: Tu dong khoi tao 2 Project (.opj + .dsn + .sim) va ve day du so do
#           nguyen ly (Schematic) cho ca 2 mach tao song vuong / tam giac:
#             1) Mach Gian Tiep (indirect_circuit.dsn - bam sat ref.png)
#             2) Mach Truc Tiep (direct_circuit.dsn   - vong kin Schmitt + RC)
#
# Cach chay trong OrCAD Capture / PSpice for TI:
#   1. Mo cua so Command Window: View -> Toolbar -> Command Window
#   2. Paste lenh sau va nhan Enter:
#      source "C:/Users/ThinkPad/Documents/EE5210_Analyze_And_Design_Of_Electric_Circuit/square_triangle_wave_generator/generate_schematics.tcl"
# ==============================================================================

namespace eval ::SqTriGen {
    variable baseDir "C:/Users/ThinkPad/Documents/EE5210_Analyze_And_Design_Of_Electric_Circuit/square_triangle_wave_generator/schematics"
    variable analogLib ""
    variable sourceLib ""
    variable capsymLib ""
    variable opampLib  ""
    variable opampPkg  ""
    variable spiceModelLib ""
    variable scale 100.0
}

proc ::SqTriGen::cstr {s} {
    return [DboTclHelper_sMakeCString $s]
}

proc ::SqTriGen::gstr {cs} {
    return [DboTclHelper_sGetConstCharPtr $cs]
}

proc ::SqTriGen::snap {v} {
    return [expr {round($v * 10.0) / 10.0}]
}

# ------------------------------------------------------------------------------
# 1. Tu dong nhan dien thu vien PSpice for TI hoac OrCAD X 25.1
# ------------------------------------------------------------------------------
proc ::SqTriGen::detect_libraries {} {
    set candidates_root {
        "C:/Cadence/PSpiceTI/tools/capture/library"
        "C:/Cadence/OrCADX_25.1/tools/capture/library"
    }
    # Uu tien thu vien cua phien ban Capture dang chay (qua GetIniPath neu co)
    if {[info commands GetIniPath] ne ""} {
        catch {
            set ini [file normalize [GetIniPath]]
            if {[string match -nocase "*PSpiceTI*" $ini]} {
                set candidates_root [list "C:/Cadence/PSpiceTI/tools/capture/library" "C:/Cadence/OrCADX_25.1/tools/capture/library"]
            } elseif {[string match -nocase "*OrCADX*" $ini]} {
                set candidates_root [list "C:/Cadence/OrCADX_25.1/tools/capture/library" "C:/Cadence/PSpiceTI/tools/capture/library"]
            }
        }
    }

    foreach root $candidates_root {
        if {[file exists "$root/pspice/analog.olb"] && [file exists "$root/capsym.olb"]} {
            set ::SqTriGen::analogLib [file normalize "$root/pspice/analog.olb"]
            set ::SqTriGen::sourceLib [file normalize "$root/pspice/source.olb"]
            set ::SqTriGen::capsymLib [file normalize "$root/capsym.olb"]
            break
        }
    }

    if {$::SqTriGen::analogLib eq ""} {
        error "Khong tim thay thu vien analog.olb / capsym.olb tren may!"
    }

    # Tim Op-Amp 741 phu hop voi phien ban dang mo
    if {[string match -nocase "*OrCADX*" $::SqTriGen::analogLib] && [file exists "C:/Cadence/OrCADX_25.1/tools/capture/library/pspice/opamp.olb"]} {
        set ::SqTriGen::opampLib "C:/Cadence/OrCADX_25.1/tools/capture/library/pspice/opamp.olb"
        set ::SqTriGen::opampPkg "uA741"
        set ::SqTriGen::spiceModelLib "C:/Cadence/OrCADX_25.1/tools/pspice/library/opamp.lib"
    } elseif {[file exists "C:/CDS_SPB_HOME/CDSSETUP/PSPTILIBDIR/LM741.OLB"]} {
        set ::SqTriGen::opampLib "C:/CDS_SPB_HOME/CDSSETUP/PSPTILIBDIR/LM741.OLB"
        set ::SqTriGen::opampPkg "LM741"
        set ::SqTriGen::spiceModelLib "C:/CDS_SPB_HOME/CDSSETUP/PSPTILIBDIR/LM741.LIB"
    } elseif {[file exists "C:/Cadence/OrCADX_25.1/tools/capture/library/pspice/opamp.olb"]} {
        set ::SqTriGen::opampLib "C:/Cadence/OrCADX_25.1/tools/capture/library/pspice/opamp.olb"
        set ::SqTriGen::opampPkg "uA741"
        set ::SqTriGen::spiceModelLib "C:/Cadence/OrCADX_25.1/tools/pspice/library/opamp.lib"
    } else {
        error "Khong tim thay thu vien LM741.OLB hoac opamp.olb!"
    }

    puts "\[SqTriGen\] Analog Lib : $::SqTriGen::analogLib"
    puts "\[SqTriGen\] Source Lib : $::SqTriGen::sourceLib"
    puts "\[SqTriGen\] CapSym Lib : $::SqTriGen::capsymLib"
    puts "\[SqTriGen\] OpAmp Lib  : $::SqTriGen::opampLib ($::SqTriGen::opampPkg)"
}

# ------------------------------------------------------------------------------
# 2. Khoi tao file .dsn rong (co SCHEMATIC1 / PAGE1 size B) + .opj + tran.sim
# ------------------------------------------------------------------------------
proc ::SqTriGen::create_project_skeleton {projDir projName stopTime} {
    file mkdir $projDir
    file mkdir "$projDir/${projName}-PSpiceFiles/SCHEMATIC1/tran"

    set dsnPath [file normalize "$projDir/${projName}.dsn"]
    set opjPath [file normalize "$projDir/${projName}.opj"]
    set simPath [file normalize "$projDir/${projName}-PSpiceFiles/SCHEMATIC1/tran.sim"]

    # Neu design dang mo trong session thi dong truoc khi tao moi
    set lSession $::DboSession_s_pDboSession
    DboSession -this $lSession
    set st [DboState]

    catch {
        set existing [$lSession GetOpenDesign [cstr [file nativename $dsnPath]] $st]
        if {$existing != "NULL"} {
            $lSession RemoveDesign $existing
        }
    }
    if {[file exists $dsnPath]} {
        catch { file delete -force $dsnPath }
    }

    # Tao binary .dsn bang DboSession
    set dsn [$lSession CreateDesign [cstr [file nativename $dsnPath]] $st]
    if {$dsn == "NULL"} {
        $st -delete
        error "Khong the khoi tao file DSN: $dsnPath"
    }

    set sch [$dsn GetRootSchematic $st]
    if {$sch == "NULL"} {
        set sch [$dsn NewSchematic [cstr "SCHEMATIC1"] $st]
        catch { $dsn SetRoot $sch }
    }
    set schName [DboSchematic_sGetName $sch $st]
    if {$schName eq ""} { set schName "SCHEMATIC1" }

    set pIter [$sch NewPagesIter $st]
    set pg [$pIter NextPage $st]
    delete_DboSchematicPagesIter $pIter
    if {$pg == "NULL"} {
        set pg [$sch NewPage $st [cstr "PAGE1"] 1]
    }
    catch { $pg SetSizeName [cstr "B"] }
    set pgName [DboPage_sGetName $pg $st]
    if {$pgName eq ""} { set pgName "PAGE1" }

    $lSession SaveDesign $dsn
    $lSession RemoveDesign $dsn
    $st -delete

    # Ghi file Simulation Profile tran.sim
    set fpSim [open $simPath "w"]
    puts $fpSim "@OrCAD Simulation Server Version: 1.0

@Settings: 0 1
@General:
ProfileName= \"tran\" 
ProfileFile= \"tran.sim\" 
Connectivity= \"${schName}.net\" 
NetlistFile= \"tran.cir\" 
DataFile= \"tran.dat\" 
OutFile= \"tran.out\" 
Notes=
@#\$BEGINNOTES
@#\$ENDNOTES
@End General
@Analysis: 0 1
+0 0 0 0 
+0 \"$stopTime\" 
+1 \"\" 
+2 \"0\" 
+3 \"5us\" 
+4 \"\" 
+5 \"\" 
+6 \"\" 
@End Analysis
@Analysis: 11 1
+ 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 0 0 0 0 0 0 0 0 
+ 0 0 0 0 0 0 0 0 0
@End Analysis
@Analysis: 13 1
+0 1 1 0
@End Analysis
@Analysis: 14 1
+1 1 1 \"*\" 
@End Analysis"
    close $fpSim

    # Ghi file Project .opj (lien ket san Model Library LM741.LIB / opamp.lib)
    set modelLibWin [file nativename $::SqTriGen::spiceModelLib]
    set dsnWin      [file nativename $dsnPath]
    set fpOpj [open $opjPath "w"]
    puts $fpOpj "(ExpressProject \"$projName\"
  (ProjectVersion \"19981106\")
  (ProjectType \"Analog or A/D Mixed Mode\")
  (Folder \"Design Resources\"
    (Folder \"Library\")
    (NoModify)
    (File \".\\${projName}.dsn\"
      (Type \"Schematic Design\"))
    (BuildFileAddedOrDeleted \"x\")
    (CompileFileAddedOrDeleted \"x\")
    (DOCKED \"TRUE\")
    (DOCKING_POSITION \"59420\"))
  (Folder \"Outputs\")
  (Folder \"PSpice Resources\"
    (Folder \"Simulation Profiles\"
      (ActiveProfile \".\\${projName}-pspicefiles\\${schName}\\tran.sim\")
      (File.PSpice.{09528990-3187-11D2-BC7B-00A0C90CBF91}
         \".\\${projName}-pspicefiles\\${schName}\\tran.sim\"
        (DisplayName \"${schName}-tran\")
        (Type \"PSpice Profile\")))
    (Folder \"Model Libraries\"
      (Sort User)
      (File \"$modelLibWin\"
        (Type \"PSpiceLibrary\")
        (DisplayName \"$modelLibWin\")))
    (Folder \"Stimulus Files\"
      (Sort User))
    (Folder \"Include Files\"
      (Sort User)))
  (DefaultLibraryBrowseDirectory \"library\\PSpice\")
  (GlobalState
    (FileView
      (Path \"Design Resources\")
      (Path \"Design Resources\" \"$dsnWin\")
      (Path \"Design Resources\" \"$dsnWin\" \"$schName\")
      (Select \"Design Resources\" \"$dsnWin\" \"$schName\" \"$pgName\"))
    (HierarchyView)
    (Doc
      (Type \"COrCapturePMDoc\")
      (Frame
        (Placement \"44 0 1 -1 -1 -1 -1 0 220 0 850\"))
      (Tab 0))
    (Doc
      (Type \"COrSchematicDoc\")
      (Frame
        (Placement \"44 0 1 -1 -1 0 0 5 1500 24 860\")
        (Scroll \"0 0\")
        (Zoom \"100\")
        (Occurrence \"/\"))
      (Path \"$dsnWin\")
      (Schematic \"$schName\")
      (Page \"$pgName\"))))"
    close $fpOpj

    return [list $opjPath $dsnPath $schName $pgName]
}

# ------------------------------------------------------------------------------
# 3. Mo Project va kich hoat cua so Schematic PAGE1
# ------------------------------------------------------------------------------
proc ::SqTriGen::open_and_get_page {opjPath schName pgName} {
    Open [file nativename $opjPath]
    catch { SelectPMItem "Design Resources" }
    catch { SelectPMItem "$schName" }
    catch { SelectPMItem "${schName}/${pgName}" }
    catch { OPage "$schName" "$pgName" }

    set lSession $::DboSession_s_pDboSession
    DboSession -this $lSession
    set st [DboState]
    set dsn [$lSession GetActiveDesign]
    if {$dsn == "NULL"} {
        $st -delete
        error "Khong lay duoc ActiveDesign sau khi mo $opjPath"
    }
    set sch [$dsn GetSchematic [cstr $schName] $st]
    if {$sch == "NULL"} {
        set sch [$dsn GetRootSchematic $st]
    }
    set pg [$sch GetPage [cstr $pgName] $st]
    if {$pg == "NULL"} {
        set pIter [$sch NewPagesIter $st]
        set pg [$pIter NextPage $st]
        delete_DboSchematicPagesIter $pIter
    }
    set gran [$pg GetPhysicalGranularity]
    if {$gran > 0} {
        set ::SqTriGen::scale [expr {double($gran)}]
    }
    $st -delete
    return [list $dsn $pg]
}

# ------------------------------------------------------------------------------
# 4. Cac ham dat linh kien va truy van CHINH XAC toa do chan (HotSpot)
# ------------------------------------------------------------------------------
proc ::SqTriGen::get_part_ids {pg} {
    set st [DboState]
    set ids [list]
    set iter [$pg NewPartInstsIter $st]
    set inst [$iter NextPartInst $st]
    while {$inst != "NULL"} {
        lappend ids [$inst GetId $st]
        set inst [$iter NextPartInst $st]
    }
    delete_DboPagePartInstsIter $iter
    $st -delete
    return $ids
}

proc ::SqTriGen::place_part {pg x y libPath pkgName refDes val {rot90 0} {extraProps {}}} {
    set beforeIds [get_part_ids $pg]
    catch { UnSelectAll }

    set libNorm [file nativename $libPath]
    if {[catch { PlacePart $x $y $libNorm $pkgName "${pkgName}.Normal" 0 } err]} {
        PlacePart $x $y $libNorm $pkgName 0 0
    }

    if {$rot90 == 1} {
        catch { Rotate }
    }
    catch { UnSelectAll }

    # Tim instance vua duoc dat
    set st [DboState]
    set newInst "NULL"
    set iter [$pg NewPartInstsIter $st]
    set inst [$iter NextPartInst $st]
    while {$inst != "NULL"} {
        set id [$inst GetId $st]
        if {[lsearch -exact $beforeIds $id] == -1} {
            set newInst $inst
        }
        set inst [$iter NextPartInst $st]
    }
    delete_DboPagePartInstsIter $iter

    if {$newInst == "NULL"} {
        $st -delete
        error "Khong tim thay linh kien $refDes ($pkgName) sau khi PlacePart!"
    }

    # Hieu chinh he so ty le doc <-> inch tu linh kien dau tien (neu chua xoay)
    if {$rot90 == 0 && $x > 0.1} {
        set locX [DboGraphicInstance_sGetLocationX $newInst $st]
        if {$locX > 0} {
            set ::SqTriGen::scale [expr {double($locX) / double($x)}]
        }
    }

    # Gan Reference va Value
    catch { $newInst SetReference [cstr $refDes] }
    catch { $newInst SetEffectivePropStringValue [cstr "Reference"] [cstr $refDes] }
    if {$val ne ""} {
        catch { $newInst SetPartValue [cstr $val] }
        catch { $newInst SetEffectivePropStringValue [cstr "Value"] [cstr $val] }
    }
    foreach {pk pv} $extraProps {
        catch { $newInst SetEffectivePropStringValue [cstr $pk] [cstr $pv] }
    }

    $st -delete
    return $newInst
}

# Tra ve dictionary: pinName -> {x_inch y_inch} va danh sach tat ca cac chan
proc ::SqTriGen::get_pins_map {inst} {
    set st [DboState]
    set s $::SqTriGen::scale
    set pinDict [dict create]
    set allPins [list]

    set pIter [$inst NewPinsIter $st]
    set pin [$pIter NextPin $st]
    while {$pin != "NULL"} {
        set pname [DboPortInst_sGetPinName $pin $st]
        set pnum  [DboPortInst_sGetPinNumber $pin $st]
        set hx [expr {double([DboPortInst_sGetHotSpotX $pin $st]) / $s}]
        set hy [expr {double([DboPortInst_sGetHotSpotY $pin $st]) / $s}]
        dict set pinDict $pname [list $hx $hy]
        dict set pinDict "#$pnum" [list $hx $hy]
        lappend allPins [list $pname $hx $hy]
        set pin [$pIter NextPin $st]
    }
    delete_DboPartInstPinsIter $pIter
    $st -delete
    dict set pinDict "_ALL_" $allPins
    return $pinDict
}

# Lay 2 chan trai - phai (sap xep theo X tang dan) cho R/C nam ngang
proc ::SqTriGen::get_lr_pins {inst} {
    set pmap [get_pins_map $inst]
    set pts [dict get $pmap "_ALL_"]
    set sorted [lsort -real -index 1 $pts]
    set pL [lindex $sorted 0]
    set pR [lindex $sorted end]
    return [list [lindex $pL 1] [lindex $pL 2] [lindex $pR 1] [lindex $pR 2]]
}

# Lay 2 chan tren - duoi (sap xep theo Y tang dan, Y nho o tren) cho R/C thang dung
proc ::SqTriGen::get_tb_pins {inst} {
    set pmap [get_pins_map $inst]
    set pts [dict get $pmap "_ALL_"]
    set sorted [lsort -real -index 2 $pts]
    set pT [lindex $sorted 0]
    set pB [lindex $sorted end]
    return [list [lindex $pT 1] [lindex $pT 2] [lindex $pB 1] [lindex $pB 2]]
}

# Dam bao chan targetPin ("-" hoac "+") cua Op-Amp nam o phia TREN (Y nho hon)
proc ::SqTriGen::ensure_opamp_pin_on_top {inst targetPin} {
    set pmap [get_pins_map $inst]
    if {![dict exists $pmap "+"] || ![dict exists $pmap "-"]} {
        return
    }
    lassign [dict get $pmap "+"] px py
    lassign [dict get $pmap "-"] mx my

    set needMirror 0
    if {$targetPin eq "-" && $my > $py} {
        set needMirror 1
    } elseif {$targetPin eq "+" && $py > $my} {
        set needMirror 1
    }

    if {$needMirror} {
        set st [DboState]
        set s $::SqTriGen::scale
        set bb [$inst GetBoundingBox]
        set tl [DboTclHelper_sGetCRectTopLeft $bb]
        set br [DboTclHelper_sGetCRectBottomRight $bb]
        set cx [expr {double([DboTclHelper_sGetCPointX $tl] + [DboTclHelper_sGetCPointX $br]) / (2.0 * $s)}]
        set cy [expr {double([DboTclHelper_sGetCPointY $tl] + [DboTclHelper_sGetCPointY $br]) / (2.0 * $s)}]
        $st -delete

        catch { UnSelectAll }
        catch { SelectObject $cx $cy FALSE }
        catch { MirrorVertical }
        catch { UnSelectAll }
    }
}

# Ve day truc giao tung doan qua danh sach diem {x1 y1 x2 y2 x3 y3 ...}
proc ::SqTriGen::wire_poly {pts} {
    set n [llength $pts]
    for {set i 0} {$i <= $n - 4} {incr i 2} {
        set x1 [lindex $pts $i]
        set y1 [lindex $pts [expr {$i + 1}]]
        set x2 [lindex $pts [expr {$i + 2}]]
        set y2 [lindex $pts [expr {$i + 3}]]
        if {abs($x1 - $x2) < 1e-4 && abs($y1 - $y2) < 1e-4} {
            continue
        }
        if {abs($x1 - $x2) < 1e-4 || abs($y1 - $y2) < 1e-4} {
            PlaceWire $x1 $y1 $x2 $y2
        } else {
            # Tu dong be goc chu L neu lech ca X va Y
            PlaceWire $x1 $y1 $x2 $y1
            PlaceWire $x2 $y1 $x2 $y2
        }
    }
}

# Dat ky hieu Ground "0" ngay ben duoi chan (px, py) va noi day chinh xac toi hotspot cua Ground
proc ::SqTriGen::place_gnd_below {pg px py {dy 0.30}} {
    set st [DboState]
    set before [list]
    set gIter [$pg NewGlobalsIter $st]
    set g [$gIter NextGlobal $st]
    while {$g != "NULL"} {
        lappend before [$g GetId $st]
        set g [$gIter NextGlobal $st]
    }
    delete_DboPageGlobalsIter $gIter

    set gy [expr {$py + $dy}]
    PlaceGround $px $gy [file nativename $::SqTriGen::capsymLib] "0" "0"
    catch { UnSelectAll }

    set s $::SqTriGen::scale
    set ghx $px
    set ghy $gy
    set gIter2 [$pg NewGlobalsIter $st]
    set g [$gIter2 NextGlobal $st]
    while {$g != "NULL"} {
        if {[lsearch -exact $before [$g GetId $st]] == -1} {
            set ghx [expr {double([DboNetSymbolInstance_sGetHotSpotX $g $st]) / $s}]
            set ghy [expr {double([DboNetSymbolInstance_sGetHotSpotY $g $st]) / $s}]
        }
        set g [$gIter2 NextGlobal $st]
    }
    delete_DboPageGlobalsIter $gIter2
    $st -delete

    wire_poly [list $px $py $px $ghy $ghx $ghy]
}

# Noi 2 chan nguon V+ va V- cua Op-Amp ra stub ngan gan nhan VCC va VEE
proc ::SqTriGen::wire_opamp_power {inst} {
    set pmap [get_pins_map $inst]
    lassign [dict get $pmap "OUT"] ox oy

    foreach {pinName netName} {"V+" "VCC" "V-" "VEE"} {
        if {[dict exists $pmap $pinName]} {
            lassign [dict get $pmap $pinName] vx vy
            if {$vy < $oy} {
                set ey [expr {$vy - 0.30}]
                set ay [expr {$vy - 0.20}]
            } else {
                set ey [expr {$vy + 0.30}]
                set ay [expr {$vy + 0.20}]
            }
            PlaceWire $vx $vy $vx $ey
            PlaceNetAlias $vx $ay $netName
        }
    }
}

# Dat khoi nguon doi xung +/-15Vdc goc trai
proc ::SqTriGen::place_dual_supplies {pg} {
    # Nguon +15V -> VCC
    set vccInst [place_part $pg 1.20 2.00 $::SqTriGen::sourceLib "VDC" "V_VCC" "15Vdc" 0]
    set vccMap [get_pins_map $vccInst]
    if {[dict exists $vccMap "+"] && [dict exists $vccMap "-"]} {
        lassign [dict get $vccMap "+"] px py
        lassign [dict get $vccMap "-"] mx my
    } else {
        lassign [get_tb_pins $vccInst] px py mx my
    }
    PlaceWire $px $py $px [expr {$py - 0.30}]
    PlaceNetAlias $px [expr {$py - 0.20}] "VCC"
    place_gnd_below $pg $mx $my 0.30

    # Nguon -15V -> VEE (dat Value = -15Vdc, cuc + noi VEE, cuc - noi 0)
    set veeInst [place_part $pg 1.20 5.00 $::SqTriGen::sourceLib "VDC" "V_VEE" "-15Vdc" 0]
    set veeMap [get_pins_map $veeInst]
    if {[dict exists $veeMap "+"] && [dict exists $veeMap "-"]} {
        lassign [dict get $veeMap "+"] px2 py2
        lassign [dict get $veeMap "-"] mx2 my2
    } else {
        lassign [get_tb_pins $veeInst] px2 py2 mx2 my2
    }
    PlaceWire $px2 $py2 $px2 [expr {$py2 - 0.30}]
    PlaceNetAlias $px2 [expr {$py2 - 0.20}] "VEE"
    place_gnd_below $pg $mx2 $my2 0.30
}

# ==============================================================================
# 5. XAY DUNG MACH 1: MACH TAO SONG VUONG / TAM GIAC GIAN TIEP (ref.png)
# ==============================================================================
proc ::SqTriGen::build_indirect_circuit {} {
    set projDir "$::SqTriGen::baseDir/indirect_circuit"
    lassign [create_project_skeleton $projDir "indirect_circuit" "60ms"] opjPath dsnPath schName pgName
    lassign [open_and_get_page $opjPath $schName $pgName] dsn pg

    # 5.1. Nguon doi xung +/-15Vdc
    place_dual_supplies $pg

    # 5.2. Tang 1: Dao dong da hai tu kich (IC1 + R1, C1, R2, R3)
    set ic1 [place_part $pg 4.20 3.20 $::SqTriGen::opampLib $::SqTriGen::opampPkg "IC1" "" 0]
    ensure_opamp_pin_on_top $ic1 "-"
    wire_opamp_power $ic1
    set ic1Map [get_pins_map $ic1]
    lassign [dict get $ic1Map "-"]   u1_mx u1_my
    lassign [dict get $ic1Map "+"]   u1_px u1_py
    lassign [dict get $ic1Map "OUT"] u1_ox u1_oy

    set r1 [place_part $pg 3.30 1.60 $::SqTriGen::analogLib "R" "R1" "10k" 0]
    lassign [get_lr_pins $r1] r1_lx r1_ly r1_rx r1_ry

    set c1 [place_part $pg 2.60 4.50 $::SqTriGen::analogLib "C" "C1" "0.1u" 1 [list "IC" "0.1V"]]
    lassign [get_tb_pins $c1] c1_tx c1_ty c1_bx c1_by

    set r2 [place_part $pg 5.60 4.10 $::SqTriGen::analogLib "R" "R2" "10k" 1]
    lassign [get_tb_pins $r2] r2_tx r2_ty r2_bx r2_by

    set r3 [place_part $pg 5.60 5.50 $::SqTriGen::analogLib "R" "R3" "10k" 1]
    lassign [get_tb_pins $r3] r3_tx r3_ty r3_bx r3_by

    # Day nut N_INV1 (IC1-, C1 top, R1 left)
    set x_inv1 $c1_tx
    wire_poly [list $u1_mx $u1_my $x_inv1 $u1_my]
    wire_poly [list $c1_tx $c1_ty $x_inv1 $u1_my]
    wire_poly [list $x_inv1 $u1_my $x_inv1 $r1_ly $r1_lx $r1_ly]
    place_gnd_below $pg $c1_bx $c1_by 0.30

    # Day nut VOUT_SQUARE (IC1 OUT, R1 right, R2 top)
    set x_sq $r2_tx
    wire_poly [list $u1_ox $u1_oy $x_sq $u1_oy]
    PlaceNetAlias [snap [expr {($u1_ox + $x_sq) / 2.0}]] $u1_oy "VOUT_SQUARE"
    wire_poly [list $r1_rx $r1_ry $x_sq $r1_ry $x_sq $u1_oy]
    wire_poly [list $r2_tx $r2_ty $x_sq $u1_oy]

    # Day cau phan ap R2 - R3 ve IC1+ (N_POS1)
    wire_poly [list $r2_bx $r2_by $r3_tx $r3_ty]
    set y_div [snap [expr {($r2_by + $r3_ty) / 2.0}]]
    set x_pos1 3.50
    wire_poly [list $u1_px $u1_py $x_pos1 $u1_py $x_pos1 $y_div $r2_bx $y_div]
    place_gnd_below $pg $r3_bx $r3_by 0.30

    # 5.3. Tang 2: Mach tich phan RC thuc te (IC2 + R4, C2, R5, R6)
    set ic2 [place_part $pg 9.20 3.20 $::SqTriGen::opampLib $::SqTriGen::opampPkg "IC2" "" 0]
    ensure_opamp_pin_on_top $ic2 "-"
    wire_opamp_power $ic2
    set ic2Map [get_pins_map $ic2]
    lassign [dict get $ic2Map "-"]   u2_mx u2_my
    lassign [dict get $ic2Map "+"]   u2_px u2_py
    lassign [dict get $ic2Map "OUT"] u2_ox u2_oy

    set r4 [place_part $pg 6.70 3.00 $::SqTriGen::analogLib "R" "R4" "10k" 0]
    lassign [get_lr_pins $r4] r4_lx r4_ly r4_rx r4_ry

    set r5 [place_part $pg 9.20 1.90 $::SqTriGen::analogLib "R" "R5" "100k" 0]
    lassign [get_lr_pins $r5] r5_lx r5_ly r5_rx r5_ry

    set c2 [place_part $pg 9.20 1.10 $::SqTriGen::analogLib "C" "C2" "0.1u" 0]
    lassign [get_lr_pins $c2] c2_lx c2_ly c2_rx c2_ry

    set r6 [place_part $pg 8.50 4.60 $::SqTriGen::analogLib "R" "R6" "9.1k" 1]
    lassign [get_tb_pins $r6] r6_tx r6_ty r6_bx r6_by

    # Noi VOUT_SQUARE qua R4 vao nut N_INV2 (IC2-)
    wire_poly [list $x_sq $u1_oy $x_sq $r4_ly $r4_lx $r4_ly]
    set x_inv2 8.00
    wire_poly [list $r4_rx $r4_ry $x_inv2 $r4_ry $x_inv2 $u2_my $u2_mx $u2_my]

    # Nhanh hoi tiep song song R5 || C2 tren IC2
    wire_poly [list $r5_lx $r5_ly $x_inv2 $r5_ly $x_inv2 $u2_my]
    wire_poly [list $c2_lx $c2_ly $x_inv2 $c2_ly $x_inv2 $r5_ly]

    set x_tri 10.80
    set x_out 11.80
    wire_poly [list $u2_ox $u2_oy $x_tri $u2_oy $x_out $u2_oy]
    PlaceNetAlias 11.30 $u2_oy "VOUT_TRIANGLE"
    wire_poly [list $r5_rx $r5_ry $x_tri $r5_ry $x_tri $u2_oy]
    wire_poly [list $c2_rx $c2_ry $x_tri $c2_ry $x_tri $r5_ry]

    # Tro bu R6 noi IC2+ xuong GND
    wire_poly [list $u2_px $u2_py $r6_tx $u2_py $r6_tx $r6_ty]
    place_gnd_below $pg $r6_bx $r6_by 0.30

    catch { PlaceText 2.50 0.40 11.50 0.80 "MACH TAO SONG VUONG - TAM GIAC GIAN TIEP (Theo ref.png: f ~ 455 Hz)" }
    catch { ZoomAll }

    set lSession $::DboSession_s_pDboSession
    DboSession -this $lSession
    $lSession SaveDesign $dsn
    catch { Menu "File::Save" }
    puts "\[SqTriGen\] Da tao thanh cong Mach Gian Tiep: $dsnPath"
    return $opjPath
}

# ==============================================================================
# 6. XAY DUNG MACH 2: MACH TAO SONG VUONG / TAM GIAC TRUC TIEP (VONG KIN)
# ==============================================================================
proc ::SqTriGen::build_direct_circuit {} {
    set projDir "$::SqTriGen::baseDir/direct_circuit"
    lassign [create_project_skeleton $projDir "direct_circuit" "25ms"] opjPath dsnPath schName pgName
    lassign [open_and_get_page $opjPath $schName $pgName] dsn pg

    # 6.1. Nguon doi xung +/-15Vdc
    place_dual_supplies $pg

    # 6.2. Khoi 1: Schmitt Trigger khong dao (U1 + R1, R2)
    # Dat chan "+" cua U1 o phia TREN de noi R2 ben tren khong cat day chan "-" (noi GND ben duoi)
    set u1 [place_part $pg 4.40 3.20 $::SqTriGen::opampLib $::SqTriGen::opampPkg "U1" "" 0]
    ensure_opamp_pin_on_top $u1 "+"
    wire_opamp_power $u1
    set u1Map [get_pins_map $u1]
    lassign [dict get $u1Map "+"]   u1_px u1_py
    lassign [dict get $u1Map "-"]   u1_mx u1_my
    lassign [dict get $u1Map "OUT"] u1_ox u1_oy

    set r2 [place_part $pg 4.40 1.60 $::SqTriGen::analogLib "R" "R2" "20k" 0]
    lassign [get_lr_pins $r2] r2_lx r2_ly r2_rx r2_ry

    set r1 [place_part $pg 2.50 2.80 $::SqTriGen::analogLib "R" "R1" "10k" 0]
    lassign [get_lr_pins $r1] r1_lx r1_ly r1_rx r1_ry

    # Chan U1- noi xuong GND
    set x_inv1 3.90
    wire_poly [list $u1_mx $u1_my $x_inv1 $u1_my $x_inv1 4.50]
    place_gnd_below $pg $x_inv1 4.50 0.20

    # Nut N_POS1 (U1+, R1 right, R2 left)
    set x_pos1 3.40
    wire_poly [list $u1_px $u1_py $x_pos1 $u1_py]
    wire_poly [list $r2_lx $r2_ly $x_pos1 $r2_ly $x_pos1 $u1_py]
    wire_poly [list $r1_rx $r1_ry $x_pos1 $r1_ry $x_pos1 $u1_py]

    # Ngo ra VOUT_SQUARE (U1 OUT, R2 right)
    set x_sq 5.80
    wire_poly [list $u1_ox $u1_oy $x_sq $u1_oy]
    PlaceNetAlias [snap [expr {($u1_ox + $x_sq) / 2.0}]] $u1_oy "VOUT_SQUARE"
    wire_poly [list $r2_rx $r2_ry $x_sq $r2_ry $x_sq $u1_oy]

    # 6.3. Khoi 2: Mach tich phan dao RC (U2 + R3, C1, R4)
    set u2 [place_part $pg 9.00 3.20 $::SqTriGen::opampLib $::SqTriGen::opampPkg "U2" "" 0]
    ensure_opamp_pin_on_top $u2 "-"
    wire_opamp_power $u2
    set u2Map [get_pins_map $u2]
    lassign [dict get $u2Map "-"]   u2_mx u2_my
    lassign [dict get $u2Map "+"]   u2_px u2_py
    lassign [dict get $u2Map "OUT"] u2_ox u2_oy

    set r3 [place_part $pg 6.60 3.00 $::SqTriGen::analogLib "R" "R3" "10k" 0]
    lassign [get_lr_pins $r3] r3_lx r3_ly r3_rx r3_ry

    set c1 [place_part $pg 9.00 1.60 $::SqTriGen::analogLib "C" "C1" "0.1u" 0 [list "IC" "0.1V"]]
    lassign [get_lr_pins $c1] c1_lx c1_ly c1_rx c1_ry

    set r4 [place_part $pg 8.30 4.50 $::SqTriGen::analogLib "R" "R4" "10k" 1]
    lassign [get_tb_pins $r4] r4_tx r4_ty r4_bx r4_by

    # Noi VOUT_SQUARE qua R3 vao nut N_INV2 (U2-, C1 left)
    wire_poly [list $x_sq $u1_oy $x_sq $r3_ly $r3_lx $r3_ly]
    set x_inv2 7.80
    wire_poly [list $r3_rx $r3_ry $x_inv2 $r3_ry $x_inv2 $u2_my $u2_mx $u2_my]
    wire_poly [list $c1_lx $c1_ly $x_inv2 $c1_ly $x_inv2 $u2_my]

    # Ngo ra VOUT_TRIANGLE (U2 OUT, C1 right) va duong hoi tiep vong kin ve R1 left
    set x_tri 10.60
    set x_out 11.60
    wire_poly [list $u2_ox $u2_oy $x_tri $u2_oy $x_out $u2_oy]
    PlaceNetAlias 11.10 $u2_oy "VOUT_TRIANGLE"
    wire_poly [list $c1_rx $c1_ry $x_tri $c1_ry $x_tri $u2_oy]

    # Duong hoi tiep toan cuc tu VOUT_TRIANGLE vong duoi day mach ve dau trai R1
    set y_loop 6.30
    set x_loop 2.10
    wire_poly [list $x_tri $u2_oy $x_tri $y_loop $x_loop $y_loop $x_loop $r1_ly $r1_lx $r1_ly]

    # Tro bu R4 noi U2+ xuong GND
    wire_poly [list $u2_px $u2_py $r4_tx $u2_py $r4_tx $r4_ty]
    place_gnd_below $pg $r4_bx $r4_by 0.30

    catch { PlaceText 2.50 0.40 11.50 0.80 "MACH TAO SONG VUONG - TAM GIAC TRUC TIEP (Vong kin Schmitt + Integrator: f = 500 Hz)" }
    catch { ZoomAll }

    set lSession $::DboSession_s_pDboSession
    DboSession -this $lSession
    $lSession SaveDesign $dsn
    catch { Menu "File::Save" }
    puts "\[SqTriGen\] Da tao thanh cong Mach Truc Tiep: $dsnPath"
    return $opjPath
}

# ==============================================================================
# 7. CHAY TOAN BO QUY TRINH
# ==============================================================================
proc ::SqTriGen::run {} {
    puts "======================================================================"
    puts "\[SqTriGen\] Bat dau tu dong tao 2 Schematic (.dsn + .opj + .sim)..."
    puts "======================================================================"
    detect_libraries
    set indirectOpj [build_indirect_circuit]
    set directOpj   [build_direct_circuit]
    puts "======================================================================"
    puts "\[SqTriGen\] HOAN TAT! Da tao xong 2 bo Schematic san sang mo phong:"
    puts "  1. Mach Gian Tiep : $indirectOpj"
    puts "  2. Mach Truc Tiep : $directOpj"
    puts "Ban co the nhan PSpice -> Run ngay tren cua so Capture de xem dang song!"
    puts "======================================================================"
}

::SqTriGen::run
