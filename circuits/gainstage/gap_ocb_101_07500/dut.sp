* Analog Circuits SKY130, ocb_sky130_101_07500. See docs/source-audit.md.
.subckt gap_ocb_101_07500 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n10 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
G8 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C11 vin1 vout1 1p
R12 vin1 vout1 10k
R13 vin1 vout1 10k
${prefix}14 vout1 n4 n8 vss ${nmos} ${width}
${prefix}15 vout1 n12 vdd vdd ${pmos} ${mir}
G16 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n4 n9 vss ${nmos} ${width}
${prefix}20 vout1 n13 vdd vdd ${pmos} ${mir}
G21 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n13 n13 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n4 n5 1p
R25 n5 vout1 10k
.ends gap_ocb_101_07500
