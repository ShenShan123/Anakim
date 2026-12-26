* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_ocb_101_02190 vdd vin1 vout1 vss
${prefix}1 n4 vin1 n10 vss ${nmos} ${width}
${prefix}2 n4 n17 vdd vdd ${pmos} ${mir}
G3 n10 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}4 n17 n17 vdd vdd ${pmos} ${mir}
G5 n17 vss cur='v(vdd,vss)*vb*10u/vd'
R6 vin1 n6 10k
C7 n6 n5 1p
${prefix}8 n7 n4 n11 vss ${nmos} ${width}
${prefix}9 n7 n18 vdd vdd ${pmos} ${mir}
G10 n11 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}11 n18 n18 vdd vdd ${pmos} ${mir}
G12 n18 vss cur='v(vdd,vss)*vb*10u/vd'
C13 n4 n8 1p
R14 n8 n7 10k
${prefix}15 vout1 n4 n12 vss ${nmos} ${width}
${prefix}16 vout1 n19 vdd vdd ${pmos} ${mir}
G17 n12 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}18 n19 n19 vdd vdd ${pmos} ${mir}
G19 n19 vss cur='v(vdd,vss)*vb*10u/vd'
R20 n4 vout1 10k
${prefix}21 n9 n4 n13 vss ${nmos} ${width}
${prefix}22 n9 n20 vdd vdd ${pmos} ${mir}
G23 n13 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}24 n20 n20 vdd vdd ${pmos} ${mir}
G25 n20 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}26 n9 n5 n14 vss ${nmos} ${width}
${prefix}27 n9 n21 vdd vdd ${pmos} ${mir}
G28 n14 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}29 n21 n21 vdd vdd ${pmos} ${mir}
G30 n21 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}31 n9 n7 n15 vss ${nmos} ${width}
${prefix}32 n9 n22 vdd vdd ${pmos} ${mir}
G33 n15 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}34 n22 n22 vdd vdd ${pmos} ${mir}
G35 n22 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}36 vout1 n9 n16 vss ${nmos} ${width}
${prefix}37 vout1 n23 vdd vdd ${pmos} ${mir}
G38 n16 vss cur='v(vdd,vss)*vb*10u/vd'
${prefix}39 n23 n23 vdd vdd ${pmos} ${mir}
G40 n23 vss cur='v(vdd,vss)*vb*10u/vd'
C41 n9 vout1 1p
.ends sky_ocb_101_02190
