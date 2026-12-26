* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2380 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n20 n16 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n14 n20 vss ${nmos} ${width}
${prefix}4 n24 n14 n17 vss ${nmos} ${width}
${prefix}5 n23 vref1 n12 vss ${nmos} ${width}
${prefix}6 n19 n24 n12 vss ${nmos} ${width}
${prefix}7 n12 n13 vss vss ${nmos} ${width}
${prefix}8 n16 vb2 n19 vdd ${pmos} ${mir}
${prefix}9 n24 vb2 n23 vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n14 n14 n13 vss ${nmos} ${width}
${prefix}13 n13 n13 vss vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 vb3 vss vss ${nmos} ${width}
${prefix}16 n11 vb3 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n15 vdd vdd ${pmos} ${mir}
R19 vb3 n11 10k
${prefix}20 vout2 n16 vout1 vdd ${pmos} ${mir}
${prefix}21 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}22 n18 n24 n21 vdd ${pmos} ${mir}
${prefix}23 n21 vb5 vin1 vdd ${pmos} ${mir}
${prefix}24 n16 n16 n22 vdd ${pmos} ${mir}
${prefix}25 n22 n24 vin1 vdd ${pmos} ${mir}
${prefix}26 vout2 n18 vss vss ${nmos} ${width}
${prefix}27 vout2 vb4 vss vss ${nmos} ${width}
${prefix}28 n18 n18 vss vss ${nmos} ${width}
${prefix}29 n16 vb4 vss vss ${nmos} ${width}
.ends sky_at_2380
