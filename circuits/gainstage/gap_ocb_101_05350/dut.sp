* Analog Circuits SKY130, ocb_sky130_101_05350. See docs/source-audit.md.
.subckt gap_ocb_101_05350 vdd vin1 vout1 vss
R1 vin1 n4 10k
${prefix}2 n5 vin1 n6 vss ${nmos} ${width}
${prefix}3 n5 n11 vdd vdd ${pmos} ${mir}
G4 n6 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
G6 n11 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n7 vss ${nmos} ${width}
${prefix}9 n5 n12 vdd vdd ${pmos} ${mir}
G10 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
G12 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 vout1 n5 n8 vss ${nmos} ${width}
${prefix}15 vout1 n13 vdd vdd ${pmos} ${mir}
G16 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
G18 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n5 n9 vss ${nmos} ${width}
${prefix}20 vout1 n14 vdd vdd ${pmos} ${mir}
G21 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n14 n14 vdd vdd ${pmos} ${mir}
G23 n14 vss cur='v(vdd,vss)*vb*10u/vd'
R24 n5 vout1 10k
${prefix}25 vout1 n5 n10 vss ${nmos} ${width}
${prefix}26 vout1 n15 vdd vdd ${pmos} ${mir}
G27 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
G29 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C30 n5 vout1 1p
R31 n5 vout1 10k
.ends gap_ocb_101_05350
