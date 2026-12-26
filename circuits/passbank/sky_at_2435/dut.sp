* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2435 vb1 vb2 vb3 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n18 n18 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n18 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n19 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
R16 vdd n10 10k
${prefix}17 n18 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}20 n10 n18 vdd vdd ${pmos} ${mir}
${prefix}21 vout2 n12 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}23 n15 n18 n16 vdd ${pmos} ${mir}
${prefix}24 n16 vb2 vin1 vdd ${pmos} ${mir}
${prefix}25 n12 n12 n17 vdd ${pmos} ${mir}
${prefix}26 n17 n18 vin1 vdd ${pmos} ${mir}
${prefix}27 vout2 n15 vss vss ${nmos} ${width}
${prefix}28 vout2 vb3 vss vss ${nmos} ${width}
${prefix}29 n15 n15 vss vss ${nmos} ${width}
${prefix}30 n12 vb3 vss vss ${nmos} ${width}
.ends sky_at_2435
