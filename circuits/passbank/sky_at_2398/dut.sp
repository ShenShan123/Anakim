* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2398 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n20 n22 n15 n17 ${pmos} ${mir}
${prefix}2 n21 vref1 n15 n17 ${pmos} ${mir}
${prefix}3 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb2 n19 vdd ${pmos} ${mir}
${prefix}5 n22 vb2 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n12 vss vss ${nmos} ${width}
${prefix}9 n20 n12 vss vss ${nmos} ${width}
${prefix}10 n16 n13 n21 vss ${nmos} ${width}
${prefix}11 n22 n13 n20 vss ${nmos} ${width}
${prefix}12 n13 n13 n12 vss ${nmos} ${width}
${prefix}13 n12 n12 vss vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb3 vss vss ${nmos} ${width}
${prefix}16 n11 vb3 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n14 vdd vdd ${pmos} ${mir}
R19 vb3 n11 10k
${prefix}20 vout2 n15 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}22 n19 n22 n20 vdd ${pmos} ${mir}
${prefix}23 n20 vb5 vin1 vdd ${pmos} ${mir}
${prefix}24 n15 n15 n21 vdd ${pmos} ${mir}
${prefix}25 n21 n22 vin1 vdd ${pmos} ${mir}
${prefix}26 vout2 n19 vss vss ${nmos} ${width}
${prefix}27 vout2 vb4 vss vss ${nmos} ${width}
${prefix}28 n19 n19 vss vss ${nmos} ${width}
${prefix}29 n15 vb4 vss vss ${nmos} ${width}
.ends sky_at_2398
