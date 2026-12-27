* Analog Circuits SKY130, ocb_sky130_101_04942. See docs/source-audit.md.
.subckt gap_ocb_101_04942 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n9 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n5 1p
R7 n5 n4 10k
${prefix}8 n6 vin1 n10 vss ${nmos} ${width}
${prefix}9 n6 n16 vdd vdd ${pmos} ${mir}
G10 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
G12 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C13 vin1 n6 1p
${prefix}14 n6 n4 n11 vss ${nmos} ${width}
${prefix}15 n6 n17 vdd vdd ${pmos} ${mir}
G16 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
G18 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C19 n4 n6 1p
R20 n6 n7 10k
C21 n6 n7 1p
${prefix}22 n8 n6 n12 vss ${nmos} ${width}
${prefix}23 n8 n18 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C27 n6 n8 1p
${prefix}28 n8 n7 n13 vss ${nmos} ${width}
${prefix}29 n8 n19 vdd vdd ${pmos} ${mir}
G30 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n19 n19 vdd vdd ${pmos} ${mir}
G32 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C33 n7 n8 1p
${prefix}34 vout1 n8 n14 vss ${nmos} ${width}
${prefix}35 vout1 n20 vdd vdd ${pmos} ${mir}
G36 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}37 n20 n20 vdd vdd ${pmos} ${mir}
G38 n20 vss cur='v(vdd,vss)*vb*10u/vd'
.ends gap_ocb_101_04942
