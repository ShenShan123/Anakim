* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2410 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n19 n21 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vref1 n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}5 n21 vb3 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 vb2 vss vss ${nmos} ${width}
${prefix}9 n19 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n12 n20 vss ${nmos} ${width}
${prefix}11 n21 n12 n19 vss ${nmos} ${width}
${prefix}12 n21 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n21 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n13 n14 vb4 vss ${nmos} ${width}
${prefix}17 n14 vb4 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}22 n18 n21 n19 vdd ${pmos} ${mir}
${prefix}23 n19 vb6 vin1 vdd ${pmos} ${mir}
${prefix}24 n14 n14 n20 vdd ${pmos} ${mir}
${prefix}25 n20 n21 vin1 vdd ${pmos} ${mir}
${prefix}26 vout2 n18 vss vss ${nmos} ${width}
${prefix}27 vout2 vb5 vss vss ${nmos} ${width}
${prefix}28 n18 n18 vss vss ${nmos} ${width}
${prefix}29 n14 vb5 vss vss ${nmos} ${width}
.ends sky_at_2410
