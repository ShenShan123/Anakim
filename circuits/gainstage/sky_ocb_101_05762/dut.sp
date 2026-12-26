* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_05762 vdd vin1 vout1 vss
R1 vin1 n4 10k
C2 vin1 n4 1p
${prefix}3 n5 vin1 n9 vss ${nmos} ${width}
${prefix}4 n5 n16 vdd vdd ${pmos} ${mir}
G5 n9 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}6 n16 n16 vdd vdd ${pmos} ${mir}
G7 n16 vss cur='v(vdd,vss)*vb*10u/vd'
C8 vin1 n5 1p
${prefix}9 n5 n4 n10 vss ${nmos} ${width}
${prefix}10 n5 n17 vdd vdd ${pmos} ${mir}
G11 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}12 n17 n17 vdd vdd ${pmos} ${mir}
G13 n17 vss cur='v(vdd,vss)*vb*10u/vd'
C14 n4 n5 1p
${prefix}15 n6 n5 n11 vss ${nmos} ${width}
${prefix}16 n6 n18 vdd vdd ${pmos} ${mir}
G17 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n18 n18 vdd vdd ${pmos} ${mir}
G19 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C20 n5 n6 1p
${prefix}21 n7 n5 n12 vss ${nmos} ${width}
${prefix}22 n7 n19 vdd vdd ${pmos} ${mir}
G23 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n19 n19 vdd vdd ${pmos} ${mir}
G25 n19 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n7 n6 n13 vss ${nmos} ${width}
${prefix}27 n7 n20 vdd vdd ${pmos} ${mir}
G28 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n20 n20 vdd vdd ${pmos} ${mir}
G30 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 vout1 n7 n14 vss ${nmos} ${width}
${prefix}32 vout1 n21 vdd vdd ${pmos} ${mir}
G33 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n21 n21 vdd vdd ${pmos} ${mir}
G35 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 vout1 n7 n15 vss ${nmos} ${width}
${prefix}37 vout1 n22 vdd vdd ${pmos} ${mir}
G38 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n22 n22 vdd vdd ${pmos} ${mir}
G40 n22 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n7 n8 1p
R42 n8 vout1 10k
.ends sky_ocb_101_05762
