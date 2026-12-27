* Analog Circuits SKY130, ocb_sky130_101_04854. See docs/source-audit.md.
.subckt gap_ocb_101_04854 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 n4 n10 vss ${nmos} ${width}
${prefix}8 n5 n16 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C12 n4 n6 1p
R13 n6 n5 10k
${prefix}14 vout1 n4 n11 vss ${nmos} ${width}
${prefix}15 vout1 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n7 1p
R20 n7 vout1 10k
R21 n4 vout1 10k
${prefix}22 n8 n4 n12 vss ${nmos} ${width}
${prefix}23 n8 n18 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n8 n5 n13 vss ${nmos} ${width}
${prefix}28 n8 n19 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n19 n19 vdd vdd ${pmos} ${mir}
G31 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 vout1 n8 n14 vss ${nmos} ${width}
${prefix}33 vout1 n20 vdd vdd ${pmos} ${mir}
G34 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n20 n20 vdd vdd ${pmos} ${mir}
G36 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C37 n8 vout1 1p
.ends gap_ocb_101_04854
