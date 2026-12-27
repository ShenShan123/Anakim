* Analog Circuits SKY130, ocb_sky130_101_03698. See docs/source-audit.md.
.subckt gap_ocb_101_03698 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n13 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
G6 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n10 vss ${nmos} ${width}
${prefix}8 n5 n14 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n14 n14 vdd vdd ${pmos} ${mir}
G11 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n11 vss ${nmos} ${width}
${prefix}13 n6 n15 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
G16 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R17 n5 n7 10k
C18 n7 vout1 1p
R19 n5 n8 10k
C20 n8 vout1 1p
${prefix}21 vout1 n6 n12 vss ${nmos} ${width}
${prefix}22 vout1 n16 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
G25 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n6 vout1 1p
.ends gap_ocb_101_03698
