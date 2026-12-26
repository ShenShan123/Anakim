* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2428 vb1 vb2 vb3 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n18 n18 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n18 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 vout2 n12 vout1 vdd ${pmos} ${mir}
${prefix}17 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}18 n15 n18 n16 vdd ${pmos} ${mir}
${prefix}19 n16 vb2 vin1 vdd ${pmos} ${mir}
${prefix}20 n12 n12 n17 vdd ${pmos} ${mir}
${prefix}21 n17 n18 vin1 vdd ${pmos} ${mir}
${prefix}22 vout2 n15 vss vss ${nmos} ${width}
${prefix}23 vout2 vb3 vss vss ${nmos} ${width}
${prefix}24 n15 n15 vss vss ${nmos} ${width}
${prefix}25 n12 vb3 vss vss ${nmos} ${width}
.ends sky_at_2428
