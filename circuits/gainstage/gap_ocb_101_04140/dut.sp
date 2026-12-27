* Analog Circuits SKY130, ocb_sky130_101_04140. See docs/source-audit.md.
.subckt gap_ocb_101_04140 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}8 vout1 n14 vdd vdd ${pmos} ${mir}
G9 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n5 1p
R13 n5 vout1 10k
R14 vin1 vout1 10k
${prefix}15 n6 n4 n10 vss ${nmos} ${width}
${prefix}16 n6 n15 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
G19 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n6 1p
${prefix}21 vout1 n4 n11 vss ${nmos} ${width}
${prefix}22 vout1 n16 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n4 n7 1p
R27 n7 vout1 10k
${prefix}28 vout1 n6 n12 vss ${nmos} ${width}
${prefix}29 vout1 n17 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
G32 n17 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04140
