* Analog Circuits SKY130, ocb_sky130_101_03916. See docs/source-audit.md.
.subckt gap_ocb_101_03916 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n9 vss ${nmos} ${width}
${prefix}4 n6 n15 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n15 n15 vdd vdd ${pmos} ${mir}
G7 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n10 vss ${nmos} ${width}
${prefix}9 n6 n16 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n7 n6 n11 vss ${nmos} ${width}
${prefix}14 n7 n17 vdd vdd ${pmos} ${mir}
G15 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
G17 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R18 n6 n7 10k
${prefix}19 n8 n6 n12 vss ${nmos} ${width}
${prefix}20 n8 n18 vdd vdd ${pmos} ${mir}
G21 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n18 n18 vdd vdd ${pmos} ${mir}
G23 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C24 n6 n8 1p
${prefix}25 n8 n7 n13 vss ${nmos} ${width}
${prefix}26 n8 n19 vdd vdd ${pmos} ${mir}
G27 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n19 n19 vdd vdd ${pmos} ${mir}
G29 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n7 n8 1p
${prefix}31 vout1 n8 n14 vss ${nmos} ${width}
${prefix}32 vout1 n20 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n20 n20 vdd vdd ${pmos} ${mir}
G35 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n8 vout1 1p
.ends gap_ocb_101_03916
