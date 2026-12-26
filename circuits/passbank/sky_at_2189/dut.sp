* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2189 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n13 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n18 vss ${nmos} ${width}
${prefix}10 n9 n10 n17 vss ${nmos} ${width}
${prefix}11 n16 vref1 n15 vss ${nmos} ${width}
${prefix}12 n13 n23 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n9 vss vss ${nmos} ${width}
${prefix}15 n17 n9 vss vss ${nmos} ${width}
${prefix}16 n24 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n24 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n14 vss vss ${nmos} ${width}
${prefix}22 n14 n14 vss vss ${nmos} ${width}
${prefix}23 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n11 vdd vdd ${pmos} ${mir}
${prefix}25 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 n9 vout1 vout1 ${nmos} ${width}
R27 n12 vss 10k
R28 n23 vss 10k
R29 vout1 n23 10k
C30 vout1 n12 1p
.ends sky_at_2189
