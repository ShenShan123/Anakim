* Analog Circuits SKY130, ocb_sky130_101_04796. See docs/source-audit.md.
.subckt gap_ocb_101_04796 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n8 vss ${nmos} ${width}
${prefix}4 n6 n12 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
G7 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n9 vss ${nmos} ${width}
${prefix}9 n6 n13 vdd vdd ${pmos} ${mir}
G10 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n7 n6 n10 vss ${nmos} ${width}
${prefix}14 n7 n14 vdd vdd ${pmos} ${mir}
G15 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n14 n14 vdd vdd ${pmos} ${mir}
G17 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n6 n7 1p
R19 n6 vout1 10k
C20 n6 vout1 1p
${prefix}21 vout1 n7 n11 vss ${nmos} ${width}
${prefix}22 vout1 n15 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
G25 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n7 vout1 1p
.ends gap_ocb_101_04796
