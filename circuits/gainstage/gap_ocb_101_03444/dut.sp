* Analog Circuits SKY130, ocb_sky130_101_03444. See docs/source-audit.md.
.subckt gap_ocb_101_03444 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}2 vout1 n13 vdd vdd ${pmos} ${mir}
G3 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 vout1 1p
R7 vin1 n4 10k
C8 vin1 n4 1p
${prefix}9 n5 vin1 n8 vss ${nmos} ${width}
${prefix}10 n5 n14 vdd vdd ${pmos} ${mir}
G11 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n5 1p
${prefix}15 n5 n4 n9 vss ${nmos} ${width}
${prefix}16 n5 n15 vdd vdd ${pmos} ${mir}
G17 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
G19 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n5 1p
${prefix}21 n6 n5 n10 vss ${nmos} ${width}
${prefix}22 n6 n16 vdd vdd ${pmos} ${mir}
G23 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 vout1 n5 n11 vss ${nmos} ${width}
${prefix}27 vout1 n17 vdd vdd ${pmos} ${mir}
G28 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n17 n17 vdd vdd ${pmos} ${mir}
G30 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C31 n5 vout1 1p
R32 n5 vout1 10k
${prefix}33 vout1 n6 n12 vss ${nmos} ${width}
${prefix}34 vout1 n18 vdd vdd ${pmos} ${mir}
G35 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n18 n18 vdd vdd ${pmos} ${mir}
G37 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n6 vout1 1p
.ends gap_ocb_101_03444
