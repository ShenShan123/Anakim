* Analog Circuits SKY130, ocb_sky130_101_06738. See docs/source-audit.md.
.subckt gap_ocb_101_06738 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n5 n15 vdd vdd ${pmos} ${mir}
G4 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n15 n15 vdd vdd ${pmos} ${mir}
G6 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n5 n4 n10 vss ${nmos} ${width}
${prefix}8 n5 n16 vdd vdd ${pmos} ${mir}
G9 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n16 n16 vdd vdd ${pmos} ${mir}
G11 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n6 n5 n11 vss ${nmos} ${width}
${prefix}13 n6 n17 vdd vdd ${pmos} ${mir}
G14 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
G16 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C17 n5 n6 1p
R18 n5 n6 10k
R19 n5 n7 10k
C20 n7 vout1 1p
${prefix}21 n8 n5 n12 vss ${nmos} ${width}
${prefix}22 n8 n18 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
G25 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n8 n6 n13 vss ${nmos} ${width}
${prefix}27 n8 n19 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n19 n19 vdd vdd ${pmos} ${mir}
G30 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 vout1 n8 n14 vss ${nmos} ${width}
${prefix}32 vout1 n20 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_06738
