* Analog Circuits SKY130, ocb_sky130_101_04878. See docs/source-audit.md.
.subckt gap_ocb_101_04878 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 n4 vout1 1p
R3 vin1 n5 10k
${prefix}4 n6 vin1 n8 vss ${nmos} ${width}
${prefix}5 n6 n12 vdd vdd ${pmos} ${mir}
G6 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}7 n12 n12 vdd vdd ${pmos} ${mir}
G8 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C9 vin1 n6 1p
${prefix}10 n6 n5 n9 vss ${nmos} ${width}
${prefix}11 n6 n13 vdd vdd ${pmos} ${mir}
G12 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}13 n13 n13 vdd vdd ${pmos} ${mir}
G14 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C15 n5 n6 1p
${prefix}16 n7 n6 n10 vss ${nmos} ${width}
${prefix}17 n7 n14 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
G20 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}21 vout1 n7 n11 vss ${nmos} ${width}
${prefix}22 vout1 n15 vdd vdd ${pmos} ${mir}
G23 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
G25 n15 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04878
