* Analog Circuits SKY130, ocb_sky130_101_05786. See docs/source-audit.md.
.subckt gap_ocb_101_05786 vdd vin1 vout1 vss
C1 vin1 n4 1p
${prefix}2 n5 vin1 n7 vss ${nmos} ${width}
${prefix}3 n5 n12 vdd vdd ${pmos} ${mir}
G4 n7 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}5 n12 n12 vdd vdd ${pmos} ${mir}
G6 n12 vss cur='v(vdd,vss)*vb*10u/vd'
C7 vin1 n5 1p
${prefix}8 n5 n4 n8 vss ${nmos} ${width}
${prefix}9 n5 n13 vdd vdd ${pmos} ${mir}
G10 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
G12 n13 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n5 1p
${prefix}14 n6 n5 n9 vss ${nmos} ${width}
${prefix}15 n6 n14 vdd vdd ${pmos} ${mir}
G16 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
G18 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 vout1 n5 n10 vss ${nmos} ${width}
${prefix}20 vout1 n15 vdd vdd ${pmos} ${mir}
G21 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
G23 n15 vss cur='v(vdd,vss)*vb*10u/vd'
R24 n5 vout1 10k
R25 n5 vout1 10k
C26 n5 vout1 1p
${prefix}27 vout1 n6 n11 vss ${nmos} ${width}
${prefix}28 vout1 n16 vdd vdd ${pmos} ${mir}
G29 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n16 n16 vdd vdd ${pmos} ${mir}
G31 n16 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_05786
