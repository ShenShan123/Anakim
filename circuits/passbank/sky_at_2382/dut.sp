* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2382 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n18 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n18 vss ${nmos} ${width}
${prefix}4 n23 n12 n15 vss ${nmos} ${width}
${prefix}5 n21 vref1 n10 vss ${nmos} ${width}
${prefix}6 n17 n23 n10 vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 n14 vb2 n17 vdd ${pmos} ${mir}
${prefix}9 n23 vb2 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 vdd n22 10k
R16 n13 vss 10k
${prefix}17 n13 n13 n22 vdd ${pmos} ${mir}
${prefix}18 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}19 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}20 n16 n23 n19 vdd ${pmos} ${mir}
${prefix}21 n19 vb4 vin1 vdd ${pmos} ${mir}
${prefix}22 n14 n14 n20 vdd ${pmos} ${mir}
${prefix}23 n20 n23 vin1 vdd ${pmos} ${mir}
${prefix}24 vout2 n16 vss vss ${nmos} ${width}
${prefix}25 vout2 vb3 vss vss ${nmos} ${width}
${prefix}26 n16 n16 vss vss ${nmos} ${width}
${prefix}27 n14 vb3 vss vss ${nmos} ${width}
.ends sky_at_2382
