* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2392 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n19 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n19 vss ${nmos} ${width}
${prefix}4 n23 n13 n16 vss ${nmos} ${width}
${prefix}5 n22 vref1 n12 vss ${nmos} ${width}
${prefix}6 n18 n23 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 n23 vb3 n22 vdd ${pmos} ${mir}
${prefix}10 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n23 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n23 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n14 n15 vb4 vss ${nmos} ${width}
${prefix}17 n15 vb4 vss vss ${nmos} ${width}
${prefix}18 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n15 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vout2 n15 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}22 n17 n23 n20 vdd ${pmos} ${mir}
${prefix}23 n20 vb6 vin1 vdd ${pmos} ${mir}
${prefix}24 n15 n15 n21 vdd ${pmos} ${mir}
${prefix}25 n21 n23 vin1 vdd ${pmos} ${mir}
${prefix}26 vout2 n17 vss vss ${nmos} ${width}
${prefix}27 vout2 vb5 vss vss ${nmos} ${width}
${prefix}28 n17 n17 vss vss ${nmos} ${width}
${prefix}29 n15 vb5 vss vss ${nmos} ${width}
.ends sky_at_2392
