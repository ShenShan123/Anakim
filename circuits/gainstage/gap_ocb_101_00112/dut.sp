* Analog Circuits SKY130, ocb_sky130_101_00112. See docs/source-audit.md.
.subckt gap_ocb_101_00112 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 n6 10k
C4 n6 n5 1p
${prefix}5 n7 vin1 n9 vss ${nmos} ${width}
${prefix}6 n7 n14 vdd vdd ${pmos} ${mir}
G7 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
G9 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C10 vin1 n7 1p
${prefix}11 n7 n4 n10 vss ${nmos} ${width}
${prefix}12 n7 n15 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
G15 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n7 1p
${prefix}17 n7 n5 n11 vss ${nmos} ${width}
${prefix}18 n7 n16 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n7 1p
${prefix}23 n8 n7 n12 vss ${nmos} ${width}
${prefix}24 n8 n17 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 vout1 n8 n13 vss ${nmos} ${width}
${prefix}29 vout1 n18 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
G32 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n8 vout1 1p
.ends gap_ocb_101_00112
