* Analog Circuits SKY130, ocb_sky130_101_03536. See docs/source-audit.md.
.subckt gap_ocb_101_03536 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 vin1 n5 1p
R9 vin1 n6 10k
C10 vin1 n6 1p
${prefix}11 vout1 n4 n9 vss ${nmos} ${width}
${prefix}12 vout1 n15 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n15 n15 vdd vdd ${pmos} ${mir}
G15 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 vout1 1p
${prefix}17 n7 n4 n10 vss ${nmos} ${width}
${prefix}18 n7 n16 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
G21 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n4 n7 1p
${prefix}23 n7 n5 n11 vss ${nmos} ${width}
${prefix}24 n7 n17 vdd vdd ${pmos} ${mir}
G25 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n17 n17 vdd vdd ${pmos} ${mir}
G27 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n5 n7 1p
${prefix}29 n7 n6 n12 vss ${nmos} ${width}
${prefix}30 n7 n18 vdd vdd ${pmos} ${mir}
G31 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n18 n18 vdd vdd ${pmos} ${mir}
G33 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C34 n6 n7 1p
${prefix}35 vout1 n7 n13 vss ${nmos} ${width}
${prefix}36 vout1 n19 vdd vdd ${pmos} ${mir}
G37 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 n19 n19 vdd vdd ${pmos} ${mir}
G39 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C40 n7 vout1 1p
.ends gap_ocb_101_03536
