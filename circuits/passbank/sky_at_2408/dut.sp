* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2408 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n18 n20 n13 n15 ${pmos} ${mir}
${prefix}2 n19 vref1 n13 n15 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n17 vdd ${pmos} ${mir}
${prefix}5 n20 vb3 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n19 vb2 vss vss ${nmos} ${width}
${prefix}9 n18 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n11 n19 vss ${nmos} ${width}
${prefix}11 n20 n11 n18 vss ${nmos} ${width}
${prefix}12 n20 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n20 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 vout2 n13 vout1 vdd ${pmos} ${mir}
${prefix}18 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}19 n17 n20 n18 vdd ${pmos} ${mir}
${prefix}20 n18 vb5 vin1 vdd ${pmos} ${mir}
${prefix}21 n13 n13 n19 vdd ${pmos} ${mir}
${prefix}22 n19 n20 vin1 vdd ${pmos} ${mir}
${prefix}23 vout2 n17 vss vss ${nmos} ${width}
${prefix}24 vout2 vb4 vss vss ${nmos} ${width}
${prefix}25 n17 n17 vss vss ${nmos} ${width}
${prefix}26 n13 vb4 vss vss ${nmos} ${width}
.ends sky_at_2408
