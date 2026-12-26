* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05384 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C6 vin1 n4 1p
${prefix}7 n5 vin1 n11 vss ${nmos} ${width}
${prefix}8 n5 n18 vdd vdd ${pmos} ${mir}
G9 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}10 n18 n18 vdd vdd ${pmos} ${mir}
G11 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C12 vin1 n6 1p
R13 n6 n5 10k
R14 vin1 n8 10k
C15 n8 n7 1p
${prefix}16 vout1 n4 n12 vss ${nmos} ${width}
${prefix}17 vout1 n19 vdd vdd ${pmos} ${mir}
G18 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}19 n19 n19 vdd vdd ${pmos} ${mir}
G20 n19 vss cur='v(vdd,vss)*vb*10u/vd'
C21 n4 vout1 1p
R22 n4 vout1 10k
${prefix}23 n9 n4 n13 vss ${nmos} ${width}
${prefix}24 n9 n20 vdd vdd ${pmos} ${mir}
G25 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n20 n20 vdd vdd ${pmos} ${mir}
G27 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}28 n9 n5 n14 vss ${nmos} ${width}
${prefix}29 n9 n21 vdd vdd ${pmos} ${mir}
G30 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n21 n21 vdd vdd ${pmos} ${mir}
G32 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}33 n9 n7 n15 vss ${nmos} ${width}
${prefix}34 n9 n22 vdd vdd ${pmos} ${mir}
G35 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 n22 n22 vdd vdd ${pmos} ${mir}
G37 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}38 vout1 n9 n16 vss ${nmos} ${width}
${prefix}39 vout1 n23 vdd vdd ${pmos} ${mir}
G40 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}41 n23 n23 vdd vdd ${pmos} ${mir}
G42 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C43 n9 vout1 1p
.ends sky_ocb_101_05384
