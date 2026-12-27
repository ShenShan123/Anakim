* Analog Circuits SKY130, ocb_sky130_101_08716. See docs/source-audit.md.
.subckt gap_ocb_101_08716 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n9 vss ${nmos} ${width}
${prefix}4 n6 n13 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n13 n13 vdd vdd ${pmos} ${mir}
G7 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n6 1p
${prefix}9 n6 n4 n10 vss ${nmos} ${width}
${prefix}10 n6 n14 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n14 n14 vdd vdd ${pmos} ${mir}
G13 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n6 1p
${prefix}15 n7 n6 n11 vss ${nmos} ${width}
${prefix}16 n7 n15 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
G19 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n6 n7 1p
R21 n6 vout1 10k
C22 n6 vout1 1p
${prefix}23 vout1 n7 n12 vss ${nmos} ${width}
${prefix}24 vout1 n16 vdd vdd ${pmos} ${mir}
G25 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n16 n16 vdd vdd ${pmos} ${mir}
G27 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R28 n7 n8 10k
C29 n8 vout1 1p
.ends gap_ocb_101_08716
