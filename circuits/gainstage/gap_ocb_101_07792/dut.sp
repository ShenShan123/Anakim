* Analog Circuits SKY130, ocb_sky130_101_07792. See docs/source-audit.md.
.subckt gap_ocb_101_07792 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 vout1 n13 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n13 n13 vdd vdd ${pmos} ${mir}
G5 n13 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 vout1 10k
R7 vin1 n4 10k
C8 vin1 n4 1p
${prefix}9 n5 vin1 n9 vss ${nmos} ${width}
${prefix}10 n5 n14 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C14 vin1 n5 1p
${prefix}15 n5 n4 n10 vss ${nmos} ${width}
${prefix}16 n5 n15 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
G19 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n4 n5 1p
${prefix}21 n6 n5 n11 vss ${nmos} ${width}
${prefix}22 n6 n16 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R26 n5 n7 10k
C27 n7 vout1 1p
${prefix}28 vout1 n6 n12 vss ${nmos} ${width}
${prefix}29 vout1 n17 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
G32 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n6 vout1 1p
.ends gap_ocb_101_07792
