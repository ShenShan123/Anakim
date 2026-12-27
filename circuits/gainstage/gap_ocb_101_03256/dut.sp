* Analog Circuits SKY130, ocb_sky130_101_03256. See docs/source-audit.md.
.subckt gap_ocb_101_03256 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n8 vss ${nmos} ${width}
${prefix}4 n6 n14 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n14 n14 vdd vdd ${pmos} ${mir}
G7 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n6 1p
${prefix}9 n6 n4 n9 vss ${nmos} ${width}
${prefix}10 n6 n15 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n15 n15 vdd vdd ${pmos} ${mir}
G13 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n6 1p
${prefix}15 n7 n6 n10 vss ${nmos} ${width}
${prefix}16 n7 n16 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n16 n16 vdd vdd ${pmos} ${mir}
G19 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n6 n7 1p
${prefix}21 vout1 n6 n11 vss ${nmos} ${width}
${prefix}22 vout1 n17 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
G25 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n6 vout1 1p
R27 n6 vout1 10k
${prefix}28 vout1 n7 n12 vss ${nmos} ${width}
${prefix}29 vout1 n18 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n18 n18 vdd vdd ${pmos} ${mir}
G32 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 vout1 1p
${prefix}34 vout1 n7 n13 vss ${nmos} ${width}
${prefix}35 vout1 n19 vdd vdd ${pmos} ${mir}
G36 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n19 n19 vdd vdd ${pmos} ${mir}
G38 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C39 n7 vout1 1p
.ends gap_ocb_101_03256
