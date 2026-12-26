* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0993 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vss n10 vout1 vdd ${pmos} ${mir}
${prefix}2 vss n15 n11 vdd ${pmos} ${mir}
${prefix}3 n9 n8 n18 vdd ${pmos} ${mir}
${prefix}4 n13 n8 n19 vdd ${pmos} ${mir}
${prefix}5 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n6 n21 vdd ${pmos} ${mir}
${prefix}8 n15 n6 n20 vdd ${pmos} ${mir}
${prefix}9 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n21 n12 vdd vdd ${pmos} ${mir}
R12 n9 n14 10k
R13 n13 n8 10k
R14 n12 n6 10k
${prefix}15 vdd n11 vout1 vss ${nmos} ${width}
${prefix}16 n10 n14 vss vss ${nmos} ${width}
${prefix}17 vdd n15 n10 vss ${nmos} ${width}
${prefix}18 n16 n14 vss vss ${nmos} ${width}
${prefix}19 n17 n14 vss vss ${nmos} ${width}
${prefix}20 n14 n9 n17 vss ${nmos} ${width}
${prefix}21 n15 n9 n16 vss ${nmos} ${width}
${prefix}22 ib1 ib1 vss vss ${nmos} ${width}
${prefix}23 n7 ib1 vss vss ${nmos} ${width}
${prefix}24 n8 vin2 n7 vss ${nmos} ${width}
${prefix}25 n6 vin1 n7 vss ${nmos} ${width}
C26 vout1 vss 1p
C27 n15 vss 1p
.ends sky_at_0993
