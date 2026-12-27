* Analog Circuits SKY130, ocb_sky130_101_07098. See docs/source-audit.md.
.subckt gap_ocb_101_07098 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n8 vss ${nmos} ${width}
${prefix}4 n5 n14 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n14 n14 vdd vdd ${pmos} ${mir}
G7 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n5 1p
${prefix}9 n5 n4 n9 vss ${nmos} ${width}
${prefix}10 n5 n15 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n5 1p
R15 n5 n6 10k
C16 n5 n6 1p
${prefix}17 n7 n5 n10 vss ${nmos} ${width}
${prefix}18 n7 n16 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n7 1p
${prefix}23 n7 n6 n11 vss ${nmos} ${width}
${prefix}24 n7 n17 vdd vdd ${pmos} ${mir}
G25 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n6 n7 1p
${prefix}29 vout1 n7 n12 vss ${nmos} ${width}
${prefix}30 vout1 n18 vdd vdd ${pmos} ${mir}
G31 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n18 n18 vdd vdd ${pmos} ${mir}
G33 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 vout1 n7 n13 vss ${nmos} ${width}
${prefix}35 vout1 n19 vdd vdd ${pmos} ${mir}
G36 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n19 n19 vdd vdd ${pmos} ${mir}
G38 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n7 vout1 1p
.ends gap_ocb_101_07098
