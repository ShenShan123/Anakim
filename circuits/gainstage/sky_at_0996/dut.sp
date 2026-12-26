* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0996 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n20 vss n10 vdd ${pmos} ${mir}
${prefix}2 n12 n22 n16 vdd ${pmos} ${mir}
${prefix}3 n18 n11 n16 vdd ${pmos} ${mir}
${prefix}4 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n21 vin1 vdd vdd ${pmos} ${mir}
${prefix}12 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vb2 vdd vdd ${pmos} ${mir}
C17 vout1 n19 1p
C18 n20 vout1 1p
C19 vin1 n21 1p
${prefix}20 n19 vdd n12 vss ${nmos} ${width}
${prefix}21 n12 vb1 vss vss ${nmos} ${width}
${prefix}22 n18 vb1 vss vss ${nmos} ${width}
${prefix}23 n14 vb1 vss vss ${nmos} ${width}
${prefix}24 n11 vb1 vss vss ${nmos} ${width}
${prefix}25 n8 vb1 vss vss ${nmos} ${width}
${prefix}26 n6 vb1 vss vss ${nmos} ${width}
${prefix}27 n22 vb1 vss vss ${nmos} ${width}
${prefix}28 n12 n18 vss vss ${nmos} ${width}
${prefix}29 n18 n18 vss vss ${nmos} ${width}
${prefix}30 n12 n14 vss vss ${nmos} ${width}
${prefix}31 n11 n13 vss vss ${nmos} ${width}
${prefix}32 n13 n13 vss vss ${nmos} ${width}
${prefix}33 n9 n8 vss vss ${nmos} ${width}
${prefix}34 n21 n21 n22 vss ${nmos} ${width}
${prefix}35 n15 n12 vss vss ${nmos} ${width}
${prefix}36 vout1 n12 vss vss ${nmos} ${width}
${prefix}37 n7 vout1 n6 vss ${nmos} ${width}
${prefix}38 n10 n21 n6 vss ${nmos} ${width}
${prefix}39 n17 n17 n13 vss ${nmos} ${width}
${prefix}40 vdd vout1 n11 vss ${nmos} ${width}
.ends sky_at_0996
