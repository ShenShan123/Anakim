* Analog Circuits SKY130, ocb_sky130_101_04952. See docs/source-audit.md.
.subckt gap_ocb_101_04952 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 vout1 n14 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
G5 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
R7 n4 vout1 10k
C8 vin1 n5 1p
${prefix}9 n6 vin1 n9 vss ${nmos} ${width}
${prefix}10 n6 n15 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n6 1p
${prefix}15 n6 n5 n10 vss ${nmos} ${width}
${prefix}16 n6 n16 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 n6 1p
${prefix}21 n7 n6 n11 vss ${nmos} ${width}
${prefix}22 n7 n17 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n6 n12 vss ${nmos} ${width}
${prefix}27 vout1 n18 vdd vdd ${pmos} ${mir}
G28 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n18 n18 vdd vdd ${pmos} ${mir}
G30 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n6 vout1 1p
${prefix}32 vout1 n7 n13 vss ${nmos} ${width}
${prefix}33 vout1 n19 vdd vdd ${pmos} ${mir}
G34 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}35 n19 n19 vdd vdd ${pmos} ${mir}
G36 n19 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04952
