* Analog Circuits SKY130, ocb_sky130_101_08846. See docs/source-audit.md.
.subckt gap_ocb_101_08846 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 vout1 10k
C7 vin1 vout1 1p
${prefix}8 n5 n4 n7 vss ${nmos} ${width}
${prefix}9 n5 n12 vdd vdd ${pmos} ${mir}
G10 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
G12 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 vout1 n4 n8 vss ${nmos} ${width}
${prefix}15 vout1 n13 vdd vdd ${pmos} ${mir}
G16 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
G18 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 vout1 1p
R20 n4 vout1 10k
${prefix}21 vout1 n5 n9 vss ${nmos} ${width}
${prefix}22 vout1 n14 vdd vdd ${pmos} ${mir}
G23 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
G25 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n5 n10 vss ${nmos} ${width}
${prefix}27 vout1 n15 vdd vdd ${pmos} ${mir}
G28 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n15 n15 vdd vdd ${pmos} ${mir}
G30 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 vout1 1p
R32 n5 vout1 10k
.ends gap_ocb_101_08846
