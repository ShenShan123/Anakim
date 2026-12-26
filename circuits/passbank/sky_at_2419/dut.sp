* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2419 vb1 vb2 vb3 vdd vin1 vout1 vout2 vref1 vss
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
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n10 n12 vb1 vss ${nmos} ${width}
${prefix}14 n12 vb1 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vout2 n12 vout1 vdd ${pmos} ${mir}
${prefix}18 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}19 n15 n18 n16 vdd ${pmos} ${mir}
${prefix}20 n16 vb2 vin1 vdd ${pmos} ${mir}
${prefix}21 n12 n12 n17 vdd ${pmos} ${mir}
${prefix}22 n17 n18 vin1 vdd ${pmos} ${mir}
${prefix}23 vout2 n15 vss vss ${nmos} ${width}
${prefix}24 vout2 vb3 vss vss ${nmos} ${width}
${prefix}25 n15 n15 vss vss ${nmos} ${width}
${prefix}26 n12 vb3 vss vss ${nmos} ${width}
.ends sky_at_2419
