* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_04580 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n8 vss ${nmos} ${width}
${prefix}4 n5 n15 vdd vdd ${pmos} ${mir}
G5 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n15 n15 vdd vdd ${pmos} ${mir}
G7 n15 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n5 1p
${prefix}9 n5 n4 n9 vss ${nmos} ${width}
${prefix}10 n5 n16 vdd vdd ${pmos} ${mir}
G11 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n16 n16 vdd vdd ${pmos} ${mir}
G13 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n5 1p
${prefix}15 n6 n5 n10 vss ${nmos} ${width}
${prefix}16 n6 n17 vdd vdd ${pmos} ${mir}
G17 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n17 n17 vdd vdd ${pmos} ${mir}
G19 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 n6 1p
R21 n5 n6 10k
${prefix}22 vout1 n5 n11 vss ${nmos} ${width}
${prefix}23 vout1 n18 vdd vdd ${pmos} ${mir}
G24 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n18 n18 vdd vdd ${pmos} ${mir}
G26 n18 vss cur='v(vdd,vss)*vb*10u/vd'
R27 n5 vout1 10k
${prefix}28 n7 n5 n12 vss ${nmos} ${width}
${prefix}29 n7 n19 vdd vdd ${pmos} ${mir}
G30 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n19 n19 vdd vdd ${pmos} ${mir}
G32 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n7 n6 n13 vss ${nmos} ${width}
${prefix}34 n7 n20 vdd vdd ${pmos} ${mir}
G35 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n20 n20 vdd vdd ${pmos} ${mir}
G37 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 vout1 n7 n14 vss ${nmos} ${width}
${prefix}39 vout1 n21 vdd vdd ${pmos} ${mir}
G40 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n21 n21 vdd vdd ${pmos} ${mir}
G42 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n7 vout1 1p
.ends sky_ocb_101_04580
