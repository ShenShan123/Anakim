* Analog Circuits SKY130, ocb_sky130_101_08726. See docs/source-audit.md.
.subckt gap_ocb_101_08726 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n7 vss ${nmos} ${width}
${prefix}4 n5 n13 vdd vdd ${pmos} ${mir}
G5 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n13 n13 vdd vdd ${pmos} ${mir}
G7 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n5 n4 n8 vss ${nmos} ${width}
${prefix}9 n5 n14 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
G12 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n6 n5 n9 vss ${nmos} ${width}
${prefix}14 n6 n15 vdd vdd ${pmos} ${mir}
G15 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}16 n15 n15 vdd vdd ${pmos} ${mir}
G17 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C18 n5 n6 1p
${prefix}19 vout1 n5 n10 vss ${nmos} ${width}
${prefix}20 vout1 n16 vdd vdd ${pmos} ${mir}
G21 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n16 n16 vdd vdd ${pmos} ${mir}
G23 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R24 n5 vout1 10k
${prefix}25 vout1 n6 n11 vss ${nmos} ${width}
${prefix}26 vout1 n17 vdd vdd ${pmos} ${mir}
G27 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n17 n17 vdd vdd ${pmos} ${mir}
G29 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n6 vout1 1p
${prefix}31 vout1 n6 n12 vss ${nmos} ${width}
${prefix}32 vout1 n18 vdd vdd ${pmos} ${mir}
G33 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n18 n18 vdd vdd ${pmos} ${mir}
G35 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C36 n6 vout1 1p
.ends gap_ocb_101_08726
