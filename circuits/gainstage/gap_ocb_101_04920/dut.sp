* Analog Circuits SKY130, ocb_sky130_101_04920. See docs/source-audit.md.
.subckt gap_ocb_101_04920 vdd vin1 vout1 vss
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
R15 n5 n6 10k
${prefix}16 n7 n5 n10 vss ${nmos} ${width}
${prefix}17 n7 n15 vdd vdd ${pmos} ${mir}
G18 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
G20 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n5 n7 1p
${prefix}22 n7 n6 n11 vss ${nmos} ${width}
${prefix}23 n7 n16 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n7 1p
${prefix}28 vout1 n7 n12 vss ${nmos} ${width}
${prefix}29 vout1 n17 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
G32 n17 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04920
