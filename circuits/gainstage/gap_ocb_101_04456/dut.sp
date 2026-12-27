* Analog Circuits SKY130, ocb_sky130_101_04456. See docs/source-audit.md.
.subckt gap_ocb_101_04456 vdd vin1 vout1 vss
R1 vin1 n5 10k
C2 n5 n4 1p
${prefix}3 n6 vin1 n10 vss ${nmos} ${width}
${prefix}4 n6 n16 vdd vdd ${pmos} ${mir}
G5 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n16 n16 vdd vdd ${pmos} ${mir}
G7 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}8 n6 n4 n11 vss ${nmos} ${width}
${prefix}9 n6 n17 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n17 n17 vdd vdd ${pmos} ${mir}
G12 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R13 n6 n8 10k
C14 n8 n7 1p
${prefix}15 vout1 n6 n12 vss ${nmos} ${width}
${prefix}16 vout1 n18 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
G19 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R20 n6 vout1 10k
${prefix}21 n9 n6 n13 vss ${nmos} ${width}
${prefix}22 n9 n19 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C26 n6 n9 1p
${prefix}27 n9 n7 n14 vss ${nmos} ${width}
${prefix}28 n9 n20 vdd vdd ${pmos} ${mir}
G29 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n20 n20 vdd vdd ${pmos} ${mir}
G31 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 n9 1p
${prefix}33 vout1 n9 n15 vss ${nmos} ${width}
${prefix}34 vout1 n21 vdd vdd ${pmos} ${mir}
G35 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n21 n21 vdd vdd ${pmos} ${mir}
G37 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n9 vout1 1p
.ends gap_ocb_101_04456
