* Analog Circuits SKY130, ocb_sky130_101_04882. See docs/source-audit.md.
.subckt gap_ocb_101_04882 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n8 vss ${nmos} ${width}
${prefix}4 n5 n13 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n13 n13 vdd vdd ${pmos} ${mir}
G7 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n5 1p
${prefix}9 n5 n4 n9 vss ${nmos} ${width}
${prefix}10 n5 n14 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n5 1p
${prefix}15 n6 n5 n10 vss ${nmos} ${width}
${prefix}16 n6 n15 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
G19 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 n6 1p
${prefix}21 vout1 n6 n11 vss ${nmos} ${width}
${prefix}22 vout1 n16 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n6 vout1 1p
${prefix}27 vout1 n6 n12 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n6 n7 1p
R33 n7 vout1 10k
.ends gap_ocb_101_04882
