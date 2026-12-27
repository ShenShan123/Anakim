* Analog Circuits SKY130, ocb_sky130_101_07246. See docs/source-audit.md.
.subckt gap_ocb_101_07246 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n8 vss ${nmos} ${width}
${prefix}8 n5 n14 vdd vdd ${pmos} ${mir}
G9 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
R13 vin1 n5 10k
${prefix}14 vout1 n4 n9 vss ${nmos} ${width}
${prefix}15 vout1 n15 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
G18 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 vout1 1p
R20 n4 vout1 10k
${prefix}21 n6 n4 n10 vss ${nmos} ${width}
${prefix}22 n6 n16 vdd vdd ${pmos} ${mir}
G23 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n4 n6 1p
${prefix}27 n6 n5 n11 vss ${nmos} ${width}
${prefix}28 n6 n17 vdd vdd ${pmos} ${mir}
G29 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n5 n6 1p
${prefix}33 vout1 n6 n12 vss ${nmos} ${width}
${prefix}34 vout1 n18 vdd vdd ${pmos} ${mir}
G35 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n18 n18 vdd vdd ${pmos} ${mir}
G37 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R38 n6 vout1 10k
C39 n6 vout1 1p
.ends gap_ocb_101_07246
