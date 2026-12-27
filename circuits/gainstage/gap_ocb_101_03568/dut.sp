* Analog Circuits SKY130, ocb_sky130_101_03568. See docs/source-audit.md.
.subckt gap_ocb_101_03568 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 n4 n5 10k
C8 n4 n5 1p
R9 n4 n6 10k
C10 n6 vout1 1p
${prefix}11 n7 n4 n9 vss ${nmos} ${width}
${prefix}12 n7 n13 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
G15 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n7 1p
${prefix}17 n7 n5 n10 vss ${nmos} ${width}
${prefix}18 n7 n14 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
G21 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n7 1p
${prefix}23 vout1 n7 n11 vss ${nmos} ${width}
${prefix}24 vout1 n15 vdd vdd ${pmos} ${mir}
G25 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n15 n15 vdd vdd ${pmos} ${mir}
G27 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n7 vout1 1p
.ends gap_ocb_101_03568
