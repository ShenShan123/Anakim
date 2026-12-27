* Analog Circuits SKY130, ocb_sky130_101_02054. See docs/source-audit.md.
.subckt gap_ocb_101_02054 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n11 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 vin1 n5 10k
C8 vin1 n5 1p
R9 n4 vout1 10k
C10 n4 vout1 1p
${prefix}11 n6 n4 n8 vss ${nmos} ${width}
${prefix}12 n6 n12 vdd vdd ${pmos} ${mir}
G13 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n6 1p
${prefix}17 n6 n5 n9 vss ${nmos} ${width}
${prefix}18 n6 n13 vdd vdd ${pmos} ${mir}
G19 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n13 n13 vdd vdd ${pmos} ${mir}
G21 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n6 1p
${prefix}23 vout1 n6 n10 vss ${nmos} ${width}
${prefix}24 vout1 n14 vdd vdd ${pmos} ${mir}
G25 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n14 n14 vdd vdd ${pmos} ${mir}
G27 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C28 n6 vout1 1p
.ends gap_ocb_101_02054
