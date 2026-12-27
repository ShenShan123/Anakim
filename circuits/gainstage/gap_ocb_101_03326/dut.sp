* Analog Circuits SKY130, ocb_sky130_101_03326. See docs/source-audit.md.
.subckt gap_ocb_101_03326 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n6 10k
C8 n6 n5 1p
R9 n4 n8 10k
C10 n8 n7 1p
${prefix}11 n9 n4 n11 vss ${nmos} ${width}
${prefix}12 n9 n16 vdd vdd ${pmos} ${mir}
G13 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
G15 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n9 1p
${prefix}17 n9 n5 n12 vss ${nmos} ${width}
${prefix}18 n9 n17 vdd vdd ${pmos} ${mir}
G19 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n17 n17 vdd vdd ${pmos} ${mir}
G21 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n9 1p
${prefix}23 n9 n7 n13 vss ${nmos} ${width}
${prefix}24 n9 n18 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n18 n18 vdd vdd ${pmos} ${mir}
G27 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n7 n9 1p
${prefix}29 vout1 n9 n14 vss ${nmos} ${width}
${prefix}30 vout1 n19 vdd vdd ${pmos} ${mir}
G31 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
G33 n19 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_03326
