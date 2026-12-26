* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2374 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n27 vb1 n13 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vdd ${pmos} ${mir}
${prefix}5 n16 n27 n18 n22 ${pmos} ${mir}
${prefix}6 n19 vref1 n18 n22 ${pmos} ${mir}
${prefix}7 n18 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n16 vss vss ${nmos} ${width}
${prefix}9 n25 n19 vss vss ${nmos} ${width}
${prefix}10 n26 n16 vss vss ${nmos} ${width}
${prefix}11 n21 n19 vss vss ${nmos} ${width}
${prefix}12 n27 n14 n24 vss ${nmos} ${width}
${prefix}13 n11 n14 n25 vss ${nmos} ${width}
${prefix}14 n16 n14 n26 vss ${nmos} ${width}
${prefix}15 n19 n14 n21 vss ${nmos} ${width}
${prefix}16 n27 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n27 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n15 n17 vb3 vss ${nmos} ${width}
${prefix}21 n17 vb3 vss vss ${nmos} ${width}
${prefix}22 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}23 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}24 vout2 n17 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}26 n20 n27 n23 vdd ${pmos} ${mir}
${prefix}27 n23 vb5 vin1 vdd ${pmos} ${mir}
${prefix}28 n17 n17 n24 vdd ${pmos} ${mir}
${prefix}29 n24 n27 vin1 vdd ${pmos} ${mir}
${prefix}30 vout2 n20 vss vss ${nmos} ${width}
${prefix}31 vout2 vb4 vss vss ${nmos} ${width}
${prefix}32 n20 n20 vss vss ${nmos} ${width}
${prefix}33 n17 vb4 vss vss ${nmos} ${width}
.ends sky_at_2374
