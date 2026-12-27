* Analog Circuits SKY130, ocb_sky130_101_07656. See docs/source-audit.md.
.subckt gap_ocb_101_07656 vdd vin1 vout1 vss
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
C15 n5 n6 1p
R16 n5 vout1 10k
${prefix}17 n7 n5 n10 vss ${nmos} ${width}
${prefix}18 n7 n15 vdd vdd ${pmos} ${mir}
G19 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n15 n15 vdd vdd ${pmos} ${mir}
G21 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n7 n6 n11 vss ${nmos} ${width}
${prefix}23 n7 n16 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n16 n16 vdd vdd ${pmos} ${mir}
G26 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n7 n12 vss ${nmos} ${width}
${prefix}28 vout1 n17 vdd vdd ${pmos} ${mir}
G29 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n17 n17 vdd vdd ${pmos} ${mir}
G31 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 vout1 1p
.ends gap_ocb_101_07656
