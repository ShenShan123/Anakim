* Analog Circuits SKY130, ocb_sky130_101_04958. See docs/source-audit.md.
.subckt gap_ocb_101_04958 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n7 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n8 vss ${nmos} ${width}
${prefix}7 n5 n13 vdd vdd ${pmos} ${mir}
G8 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
G10 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 vout1 n4 n9 vss ${nmos} ${width}
${prefix}12 vout1 n14 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n14 n14 vdd vdd ${pmos} ${mir}
G15 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 vout1 1p
R17 n4 vout1 10k
${prefix}18 vout1 n4 n10 vss ${nmos} ${width}
${prefix}19 vout1 n15 vdd vdd ${pmos} ${mir}
G20 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
G22 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C23 n4 vout1 1p
R24 n4 vout1 10k
${prefix}25 vout1 n5 n11 vss ${nmos} ${width}
${prefix}26 vout1 n16 vdd vdd ${pmos} ${mir}
G27 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n16 n16 vdd vdd ${pmos} ${mir}
G29 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R30 n5 n6 10k
C31 n6 vout1 1p
.ends gap_ocb_101_04958
