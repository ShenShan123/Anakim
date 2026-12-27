* Analog Circuits SKY130, ocb_sky130_101_00630. See docs/source-audit.md.
.subckt gap_ocb_101_00630 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n6 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}8 vout1 n12 vdd vdd ${pmos} ${mir}
G9 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
G11 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 vout1 1p
R13 vin1 vout1 10k
${prefix}14 n5 n4 n8 vss ${nmos} ${width}
${prefix}15 n5 n13 vdd vdd ${pmos} ${mir}
G16 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
G18 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n5 1p
${prefix}20 vout1 n4 n9 vss ${nmos} ${width}
${prefix}21 vout1 n14 vdd vdd ${pmos} ${mir}
G22 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
G24 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C25 n4 vout1 1p
R26 n4 vout1 10k
${prefix}27 vout1 n5 n10 vss ${nmos} ${width}
${prefix}28 vout1 n15 vdd vdd ${pmos} ${mir}
G29 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n15 n15 vdd vdd ${pmos} ${mir}
G31 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n5 vout1 1p
.ends gap_ocb_101_00630
