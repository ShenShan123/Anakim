* Analog Circuits SKY130, ocb_sky130_101_03972. See docs/source-audit.md.
.subckt gap_ocb_101_03972 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n12 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
G5 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 n4 n9 vss ${nmos} ${width}
${prefix}7 n5 n13 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
G10 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 vout1 n4 n10 vss ${nmos} ${width}
${prefix}12 vout1 n14 vdd vdd ${pmos} ${mir}
G13 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n14 n14 vdd vdd ${pmos} ${mir}
G15 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n6 1p
R17 n6 vout1 10k
R18 n4 n7 10k
C19 n7 vout1 1p
C20 n4 vout1 1p
${prefix}21 vout1 n5 n11 vss ${nmos} ${width}
${prefix}22 vout1 n15 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
G25 n15 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_03972
