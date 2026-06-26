#Grid size
set size_y 40
set size_x 100
#Delay between generations in ms
set delay 10 
#Set to 1 to allow wrapping, 0 to not
set wrap 1 

#Storage
set grid ""
set cycle 0
set running 0
set paused 0

proc graceful_exit {} {
	global running
	global paused
	set running 0
	set paused 0
}

proc start_game {} {
	global running
	global paused
	set paused 0
	if {[winfo exists .controls.pause]} {
		.controls.pause configure -text "Pause"
	}
	set running 1
}

proc toggle_pause {} {
	global paused
	if {$paused} {
		set paused 0
		.controls.pause configure -text "Pause"
	} else {
		set paused 1
		.controls.pause configure -text "Resume"
	}
}

proc show_about {} {
	tk_messageBox -title "About" -message "Conway's Game of Life\n\nImplemented in Tcl\n\nPhilip Geramian 2026" -icon info -type ok
}

proc update_wrap_border {} {
	if {$::wrap} {
		.grid configure -highlightthickness 0
	} else {
		.grid configure -highlightthickness 3 -highlightbackground "#e2e8f0"
	}
}

proc toggle_wrap {} {
	global wrap
	set wrap [expr {$wrap ? 0 : 1}]
	if {[winfo exists .controls.wrap]} {
		.controls.wrap configure -text [expr {$wrap ? "Wrap: On" : "Wrap: Off"}]
	}
	update_wrap_border
}

proc rebuild_canvas_cells {} {
	global size_y
	global size_x
	set canvas_w [expr {$size_x * $::gol_cell_size}]
	set canvas_h [expr {$size_y * $::gol_cell_size}]
	.grid configure -width $canvas_w -height $canvas_h
	.grid delete all

	set ::gol_cells ""
	for {set y 0} {$y<$size_y} {incr y} {
		set row_cells ""
		for {set x 0} {$x<$size_x} {incr x} {
			set x1 [expr {$x * $::gol_cell_size}]
			set y1 [expr {$y * $::gol_cell_size}]
			set x2 [expr {$x1 + $::gol_cell_size}]
			set y2 [expr {$y1 + $::gol_cell_size}]
			set id [.grid create rectangle $x1 $y1 $x2 $y2 -fill $::gol_dead_color -outline $::gol_grid_line]
			lappend row_cells $id
		}
		lappend ::gol_cells $row_cells
	}
}

proc apply_grid_size {} {
	global size_y
	global size_x
	if {![string is integer -strict $::input_size_y] || ![string is integer -strict $::input_size_x] || $::input_size_y < 1 || $::input_size_x < 1} {
		tk_messageBox -title "Invalid Grid Size" -message "Please enter positive integers for height and width." -icon error -type ok
		return
	}
	set size_y $::input_size_y
	set size_x $::input_size_x
	restart_game
}

proc restart_game {} {
	global grid
	global cycle
	global size_y
	global size_x
	set grid ""
	set cycle 0
	if {[info exists ::gol_initialized] && $::gol_initialized} {
		rebuild_canvas_cells
	}
	gen_grid $size_y $size_x
	print_grid
}


proc gen_grid {grid_y grid_x} {
	upvar grid _grid
	for {set i 0} {$i<$grid_y} {incr i} {
		set row ""
		for {set j 0} {$j<$grid_x} {incr j} {
			lappend row [expr {[expr {int(0 + rand() * (1 - 0 + 1))}] ? "*" : " "}]
		}
		lappend _grid $row
	}
}

proc print_grid {} {
	upvar grid _grid
	upvar size_x _x
	upvar size_y _y
	upvar cycle _cycle
	if {![info exists ::gol_initialized]} {
		package require Tk
		set ::gol_cell_size 14
		set ::gol_alive_color "#00b894"
		set ::gol_dead_color "#1f2937"
		set ::gol_grid_line "#111827"

		set canvas_w [expr {$_x * $::gol_cell_size}]
		set canvas_h [expr {$_y * $::gol_cell_size}]

		wm title . "Conway's Game of Life"
		wm protocol . WM_DELETE_WINDOW graceful_exit
		menu .menubar
		. configure -menu .menubar
		menu .menubar.file -tearoff 0
		.menubar add cascade -label "File" -menu .menubar.file
		.menubar.file add command -label "Restart" -command restart_game
		.menubar.file add command -label "Pause / Resume" -command toggle_pause
		.menubar.file add separator
		.menubar.file add command -label "Exit" -command graceful_exit
		menu .menubar.help -tearoff 0
		.menubar add cascade -label "Help" -menu .menubar.help
		.menubar.help add command -label "About" -command show_about
		label .header -textvariable ::gol_status -font {Courier 12 bold} -padx 8 -pady 8
		canvas .grid -width $canvas_w -height $canvas_h -background "#0b0f14" -highlightthickness 0
		frame .controls -padx 8 -pady 6
		set ::input_size_y $_y
		set ::input_size_x $_x
		label .controls.size_label -text "Grid (H x W):"
		entry .controls.size_y -textvariable ::input_size_y -width 4 -justify right
		entry .controls.size_x -textvariable ::input_size_x -width 4 -justify right
		button .controls.apply -text "Apply Size" -command apply_grid_size -padx 10 -pady 4
		button .controls.start -text "Start" -command start_game -padx 10 -pady 4
		button .controls.pause -text "Pause" -command toggle_pause -padx 10 -pady 4
		button .controls.wrap -text [expr {$::wrap ? "Wrap: On" : "Wrap: Off"}] -command toggle_wrap -padx 10 -pady 4
		button .controls.exit -text "Exit" -command graceful_exit -padx 10 -pady 4
		button .controls.restart -text "Restart" -command restart_game -padx 10 -pady 4
		label .controls.delay_label -text "Delay (ms):"
		scale .controls.delay_scale -from 1 -to 500 -orient horizontal \
			-variable delay -length 160 -showvalue 1
		pack .controls.size_label -side left
		pack .controls.size_y -side left -padx 2
		pack .controls.size_x -side left -padx 2
		pack .controls.apply -side left -padx 6
		pack .controls.delay_label -side left -padx {12 2}
		pack .controls.delay_scale -side left
		pack .controls.exit -side right
		pack .controls.restart -side right -padx 4
		pack .controls.pause -side right -padx 4
		pack .controls.wrap -side right -padx 4
		pack .controls.start -side right -padx 4

		pack .header -side top -fill x
		pack .grid -side top
		pack .controls -side top -fill x

		rebuild_canvas_cells
		update_wrap_border
		set ::gol_initialized 1
	}

	set ::gol_status "Conway's Game of Life    Cycle: $_cycle"
	for {set y 0} {$y<$_y} {incr y} {
		set row [lindex $_grid $y]
		set row_cells [lindex $::gol_cells $y]
		for {set x 0} {$x<$_x} {incr x} {
			set cell_id [lindex $row_cells $x]
			if {[string equal "*" [lindex $row $x]]} {
				.grid itemconfigure $cell_id -fill $::gol_alive_color
			} else {
				.grid itemconfigure $cell_id -fill $::gol_dead_color
			}
		}
	}

	update idletasks
	update
}

proc update_grid {} {
	upvar grid _grid
	upvar size_y _y
	upvar size_x _x
	upvar cycle _cycle
	upvar wrap _wrap
	set new_grid ""
	for {set y 0} {$y<$_y} {incr y} {
		set row ""
		for {set x 0} {$x<$_x} {incr x} {
			set neighbors 0
			#If we are the first row, don't look above, unless wrapping
			if {[expr {$y!=0}] || $_wrap} {
				#If we are the first element, don't look left, unless wrapping
				if {[expr {$x!=0}] || $_wrap} {
					if {[string equal "*" [lindex $_grid [expr {[expr {$y==0}] && $_wrap} ? [expr {$_y-1}] : [expr {$y-1}]] [expr {[expr {$x==0}] && $_wrap} ? [expr {$_x-1}] : [expr {$x-1}]]]]} {
						incr neighbors
					}
				}
				if {[string equal "*" [lindex $_grid [expr {[expr {$y==0}] && $_wrap} ? [expr {$_y-1}] : [expr {$y-1}]] $x]]} {
					incr neighbors
				}
				#If we are the last element, don't look right, unless wrapping
				if {[expr {$x!=$_x-1}] || $_wrap} {
					if {[string equal "*" [lindex $_grid [expr {[expr {$y==0}] && $_wrap} ? [expr {$_y-1}] : [expr {$y-1}]] [expr {[expr {$x==$_x-1}] && $_wrap} ? 0 : [expr {$x+1}]]]]} {
						incr neighbors
					}
				}
			}
			#If we are the first element, don't look left, unless wrapping
			if {[expr {$x!=0} || $_wrap]} {
				if {[string equal "*" [lindex $_grid [expr {$y}] [expr {[expr {$x==0}] && $_wrap} ? [expr {$_x-1}] : [expr {$x-1}]]]]} {
					incr neighbors
				}
			}
			#If we are the last element, don't look right, unless wrapping
			if {[expr {$x!=$_x-1} || $_wrap]} {
				if {[string equal "*" [lindex $_grid $y [expr {[expr {$x==$_x-1}] && $_wrap} ? 0 : [expr {$x+1}]]]]} {
					incr neighbors
				}
			}
			#If we are the bottom row, don't look below, unless wrapping
			if {[expr {$y!=$_y-1}] || $_wrap} {
				#If we are the first element, don't look left, unless wrapping
				if {[expr {$x!=0}] || $_wrap} {
					if {[string equal "*" [lindex $_grid [expr {[expr {$y==$_y-1}] && $_wrap} ? 0 : [expr {$y+1}]] [expr {[expr {$x==0}] && $_wrap} ? [expr {$_x-1}] : [expr {$x-1}]]]]} {
						incr neighbors
					}
				}
				if {[string equal "*" [lindex $_grid [expr {[expr {$y==$_y-1}] && $_wrap} ? 0 : [expr {$y+1}]] $x]]} {
					incr neighbors
				}
				#If we are the last element, don't look right, unless wrapping
				if {[expr {$x!=$_x-1}] || $_wrap} {
					if {[string equal "*" [lindex $_grid [expr {[expr {$y==$_y-1}] && $_wrap} ? 0 : [expr {$y+1}]] [expr {[expr {$x==$_x-1}] && $_wrap} ? 0 : [expr {$x+1}]]]]} {
						incr neighbors
					}
				}
			}
			if {[string equal "*" [lindex $_grid $y $x]]} {
				if {[expr {$neighbors < 2}] || [expr {$neighbors > 3}]} {
					lappend row " "
				} else {
					lappend row "*"
				}
			} elseif {[expr {$neighbors == 3}]} {
				lappend row "*"
			} else {
				lappend row " "
			}
		}
		lappend new_grid $row
	}
	set _grid $new_grid
	incr _cycle
}


gen_grid $size_y $size_x
print_grid
vwait running
while {$running} {
	if {$paused} {
		vwait paused
	}
	if {!$running} break
	after $delay
	update_grid
	print_grid
}
if {[winfo exists .]} {
	destroy .
}