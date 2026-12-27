* Analog Circuits SKY130, ocb_sky130_101_02974. See docs/source-audit.md.
.subckt gap_ocb_101_02974 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 n4 vout1 1p
R3 vin1 n5 10k
C4 vin1 n5 1p
${prefix}5 n6 vin1 n8 vss ${nmos} ${width}
${prefix}6 n6 n12 vdd vdd ${pmos} ${mir}
G7 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
G9 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C10 vin1 n6 1p
${prefix}11 n6 n5 n9 vss ${nmos} ${width}
${prefix}12 n6 n13 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
G15 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n5 n6 1p
${prefix}17 vout1 n6 n10 vss ${nmos} ${width}
${prefix}18 vout1 n14 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
G21 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 vout1 n6 n11 vss ${nmos} ${width}
${prefix}23 vout1 n15 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n15 n15 vdd vdd ${pmos} ${mir}
G26 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n7 1p
R28 n7 vout1 10k
.ends gap_ocb_101_02974
