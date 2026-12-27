* Analog Circuits SKY130, ocb_sky130_101_07150. See docs/source-audit.md.
.subckt gap_ocb_101_07150 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n5 10k
C7 n5 vout1 1p
${prefix}8 n6 n4 n8 vss ${nmos} ${width}
${prefix}9 n6 n13 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n6 1p
${prefix}14 vout1 n4 n9 vss ${nmos} ${width}
${prefix}15 vout1 n14 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
G18 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n4 n10 vss ${nmos} ${width}
${prefix}20 vout1 n15 vdd vdd ${pmos} ${mir}
G21 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
G23 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n4 vout1 1p
R25 n4 vout1 10k
${prefix}26 vout1 n6 n11 vss ${nmos} ${width}
${prefix}27 vout1 n16 vdd vdd ${pmos} ${mir}
G28 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n16 n16 vdd vdd ${pmos} ${mir}
G30 n16 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_07150
