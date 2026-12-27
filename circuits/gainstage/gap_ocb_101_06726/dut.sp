* Analog Circuits SKY130, ocb_sky130_101_06726. See docs/source-audit.md.
.subckt gap_ocb_101_06726 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
R3 vin1 vout1 10k
C4 vin1 vout1 1p
${prefix}5 n5 vin1 n7 vss ${nmos} ${width}
${prefix}6 n5 n11 vdd vdd ${pmos} ${mir}
G7 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
G9 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C10 vin1 n5 1p
${prefix}11 n5 n4 n8 vss ${nmos} ${width}
${prefix}12 n5 n12 vdd vdd ${pmos} ${mir}
G13 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
G15 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C16 n4 n5 1p
${prefix}17 n6 n5 n9 vss ${nmos} ${width}
${prefix}18 n6 n13 vdd vdd ${pmos} ${mir}
G19 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n13 n13 vdd vdd ${pmos} ${mir}
G21 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C22 n5 n6 1p
R23 n5 vout1 10k
${prefix}24 vout1 n6 n10 vss ${nmos} ${width}
${prefix}25 vout1 n14 vdd vdd ${pmos} ${mir}
G26 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 n14 n14 vdd vdd ${pmos} ${mir}
G28 n14 vss cur='v(vdd,vss)*vb*10u/vd'
C29 n6 vout1 1p
.ends gap_ocb_101_06726
