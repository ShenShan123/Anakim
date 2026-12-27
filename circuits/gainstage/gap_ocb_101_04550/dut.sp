* Analog Circuits SKY130, ocb_sky130_101_04550. See docs/source-audit.md.
.subckt gap_ocb_101_04550 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 n5 10k
C4 n5 vout1 1p
${prefix}5 n6 vin1 n8 vss ${nmos} ${width}
${prefix}6 n6 n13 vdd vdd ${pmos} ${mir}
G7 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
G9 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C10 vin1 n6 1p
${prefix}11 n6 n4 n9 vss ${nmos} ${width}
${prefix}12 n6 n14 vdd vdd ${pmos} ${mir}
G13 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n14 n14 vdd vdd ${pmos} ${mir}
G15 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n6 1p
${prefix}17 n7 n6 n10 vss ${nmos} ${width}
${prefix}18 n7 n15 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n15 n15 vdd vdd ${pmos} ${mir}
G21 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 vout1 n7 n11 vss ${nmos} ${width}
${prefix}23 vout1 n16 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n7 vout1 1p
${prefix}28 vout1 n7 n12 vss ${nmos} ${width}
${prefix}29 vout1 n17 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
G32 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 vout1 1p
R34 n7 vout1 10k
.ends gap_ocb_101_04550
