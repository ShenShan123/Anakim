* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2411 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n20 n22 n14 n17 ${pmos} ${mir}
${prefix}2 n21 vref1 n14 n17 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 n22 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n12 n21 vss ${nmos} ${width}
${prefix}11 n22 n12 n20 vss ${nmos} ${width}
${prefix}12 n22 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n22 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n13 vdd vdd ${pmos} ${mir}
R17 n15 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n13 vb4 n15 vss ${nmos} ${width}
${prefix}20 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}22 n19 n22 n20 vdd ${pmos} ${mir}
${prefix}23 n20 vb6 vin1 vdd ${pmos} ${mir}
${prefix}24 n14 n14 n21 vdd ${pmos} ${mir}
${prefix}25 n21 n22 vin1 vdd ${pmos} ${mir}
${prefix}26 vout2 n19 vss vss ${nmos} ${width}
${prefix}27 vout2 vb5 vss vss ${nmos} ${width}
${prefix}28 n19 n19 vss vss ${nmos} ${width}
${prefix}29 n14 vb5 vss vss ${nmos} ${width}
.ends sky_at_2411
