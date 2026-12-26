* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2441 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n20 n20 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n15 vss ${nmos} ${width}
${prefix}4 n12 n20 n15 vss ${nmos} ${width}
${prefix}5 n15 n10 vss vss ${nmos} ${width}
${prefix}6 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n21 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n21 vdd vdd ${pmos} ${mir}
${prefix}15 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb2 vdd vdd ${pmos} ${mir}
R18 n14 vss 10k
${prefix}19 n11 n11 vss vss ${nmos} ${width}
${prefix}20 vb2 n11 n14 vss ${nmos} ${width}
${prefix}21 vout2 n13 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}23 n17 n20 n18 vdd ${pmos} ${mir}
${prefix}24 n18 vb4 vin1 vdd ${pmos} ${mir}
${prefix}25 n13 n13 n19 vdd ${pmos} ${mir}
${prefix}26 n19 n20 vin1 vdd ${pmos} ${mir}
${prefix}27 vout2 n17 vss vss ${nmos} ${width}
${prefix}28 vout2 vb3 vss vss ${nmos} ${width}
${prefix}29 n17 n17 vss vss ${nmos} ${width}
${prefix}30 n13 vb3 vss vss ${nmos} ${width}
.ends sky_at_2441
