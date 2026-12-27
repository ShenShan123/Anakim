* Analog Circuits SKY130, ocb_sky130_101_02094. See docs/source-audit.md.
.subckt gap_ocb_101_02094 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}2 vout1 n11 vdd vdd ${pmos} ${mir}
G3 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n11 n11 vdd vdd ${pmos} ${mir}
G5 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 vout1 1p
R7 vin1 vout1 10k
C8 vin1 n4 1p
${prefix}9 n5 vin1 n7 vss ${nmos} ${width}
${prefix}10 n5 n12 vdd vdd ${pmos} ${mir}
G11 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
G13 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n5 1p
${prefix}15 n5 n4 n8 vss ${nmos} ${width}
${prefix}16 n5 n13 vdd vdd ${pmos} ${mir}
G17 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
G19 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n5 1p
${prefix}21 vout1 n5 n9 vss ${nmos} ${width}
${prefix}22 vout1 n14 vdd vdd ${pmos} ${mir}
G23 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n14 n14 vdd vdd ${pmos} ${mir}
G25 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 vout1 1p
${prefix}27 vout1 n5 n10 vss ${nmos} ${width}
${prefix}28 vout1 n15 vdd vdd ${pmos} ${mir}
G29 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n15 n15 vdd vdd ${pmos} ${mir}
G31 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n5 vout1 1p
R33 n5 vout1 10k
.ends gap_ocb_101_02094
