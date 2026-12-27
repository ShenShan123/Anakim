* Analog Circuits SKY130, ocb_sky130_101_00090. See docs/source-audit.md.
.subckt gap_ocb_101_00090 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n7 vss ${nmos} ${width}
${prefix}4 n5 n12 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
G7 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n5 n4 n8 vss ${nmos} ${width}
${prefix}9 n5 n13 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n6 n5 n9 vss ${nmos} ${width}
${prefix}14 n6 n14 vdd vdd ${pmos} ${mir}
G15 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n14 n14 vdd vdd ${pmos} ${mir}
G17 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 n6 1p
R19 n5 vout1 10k
C20 n5 vout1 1p
${prefix}21 vout1 n5 n10 vss ${nmos} ${width}
${prefix}22 vout1 n15 vdd vdd ${pmos} ${mir}
G23 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
G25 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n5 vout1 1p
R27 n5 vout1 10k
${prefix}28 vout1 n6 n11 vss ${nmos} ${width}
${prefix}29 vout1 n16 vdd vdd ${pmos} ${mir}
G30 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n16 n16 vdd vdd ${pmos} ${mir}
G32 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n6 vout1 1p
.ends gap_ocb_101_00090
