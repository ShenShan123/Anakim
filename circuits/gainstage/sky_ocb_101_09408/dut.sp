* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_09408 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n8 vss ${nmos} ${width}
${prefix}2 n4 n15 vdd vdd ${pmos} ${mir}
G3 n8 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n15 n15 vdd vdd ${pmos} ${mir}
G5 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n5 vin1 n9 vss ${nmos} ${width}
${prefix}7 n5 n16 vdd vdd ${pmos} ${mir}
G8 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
G10 n16 vss cur='v(vdd,vss)*vb*10u/vd'
R11 n4 n6 10k
${prefix}12 n7 n4 n10 vss ${nmos} ${width}
${prefix}13 n7 n17 vdd vdd ${pmos} ${mir}
G14 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
G16 n17 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}17 n7 n5 n11 vss ${nmos} ${width}
${prefix}18 n7 n18 vdd vdd ${pmos} ${mir}
G19 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}20 n18 n18 vdd vdd ${pmos} ${mir}
G21 n18 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}22 n7 n6 n12 vss ${nmos} ${width}
${prefix}23 n7 n19 vdd vdd ${pmos} ${mir}
G24 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}25 n19 n19 vdd vdd ${pmos} ${mir}
G26 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}27 vout1 n7 n13 vss ${nmos} ${width}
${prefix}28 vout1 n20 vdd vdd ${pmos} ${mir}
G29 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}30 n20 n20 vdd vdd ${pmos} ${mir}
G31 n20 vss cur='v(vdd,vss)*vb*10u/vd'
C32 n7 vout1 1p
${prefix}33 vout1 n7 n14 vss ${nmos} ${width}
${prefix}34 vout1 n21 vdd vdd ${pmos} ${mir}
G35 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n21 n21 vdd vdd ${pmos} ${mir}
G37 n21 vss cur='v(vdd,vss)*vb*10u/vd'
C38 n7 vout1 1p
.ends sky_ocb_101_09408
