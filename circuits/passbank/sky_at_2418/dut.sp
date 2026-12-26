* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2418 vb1 vb2 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n18 n18 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n18 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 vdd n17 10k
R13 n9 vss 10k
${prefix}14 n9 n9 n17 vdd ${pmos} ${mir}
${prefix}15 vout2 n11 vout1 vdd ${pmos} ${mir}
${prefix}16 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}17 n14 n18 n15 vdd ${pmos} ${mir}
${prefix}18 n15 vb2 vin1 vdd ${pmos} ${mir}
${prefix}19 n11 n11 n16 vdd ${pmos} ${mir}
${prefix}20 n16 n18 vin1 vdd ${pmos} ${mir}
${prefix}21 vout2 n14 vss vss ${nmos} ${width}
${prefix}22 vout2 vb1 vss vss ${nmos} ${width}
${prefix}23 n14 n14 vss vss ${nmos} ${width}
${prefix}24 n11 vb1 vss vss ${nmos} ${width}
.ends sky_at_2418
