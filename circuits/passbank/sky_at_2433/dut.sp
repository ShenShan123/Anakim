* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2433 vb1 vb2 vb3 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n19 n19 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n19 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n19 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 n10 n18 10k
R15 vdd n18 10k
R16 vdd n10 10k
${prefix}17 n18 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 vout2 n12 vout1 vdd ${pmos} ${mir}
${prefix}20 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}21 n15 n19 n16 vdd ${pmos} ${mir}
${prefix}22 n16 vb2 vin1 vdd ${pmos} ${mir}
${prefix}23 n12 n12 n17 vdd ${pmos} ${mir}
${prefix}24 n17 n19 vin1 vdd ${pmos} ${mir}
${prefix}25 vout2 n15 vss vss ${nmos} ${width}
${prefix}26 vout2 vb3 vss vss ${nmos} ${width}
${prefix}27 n15 n15 vss vss ${nmos} ${width}
${prefix}28 n12 vb3 vss vss ${nmos} ${width}
.ends sky_at_2433
