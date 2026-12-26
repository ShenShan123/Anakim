* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2372 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n26 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n26 n17 n21 ${pmos} ${mir}
${prefix}6 n18 vref1 n17 n21 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n15 vss vss ${nmos} ${width}
${prefix}9 n24 n18 vss vss ${nmos} ${width}
${prefix}10 n25 n15 vss vss ${nmos} ${width}
${prefix}11 n20 n18 vss vss ${nmos} ${width}
${prefix}12 n26 n13 n23 vss ${nmos} ${width}
${prefix}13 n10 n13 n24 vss ${nmos} ${width}
${prefix}14 n15 n13 n25 vss ${nmos} ${width}
${prefix}15 n18 n13 n20 vss ${nmos} ${width}
${prefix}16 n26 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n26 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
R19 n14 vss 10k
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}21 vout2 n16 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}23 n19 n26 n22 vdd ${pmos} ${mir}
${prefix}24 n22 vb4 vin1 vdd ${pmos} ${mir}
${prefix}25 n16 n16 n23 vdd ${pmos} ${mir}
${prefix}26 n23 n26 vin1 vdd ${pmos} ${mir}
${prefix}27 vout2 n19 vss vss ${nmos} ${width}
${prefix}28 vout2 vb3 vss vss ${nmos} ${width}
${prefix}29 n19 n19 vss vss ${nmos} ${width}
${prefix}30 n16 vb3 vss vss ${nmos} ${width}
.ends sky_at_2372
