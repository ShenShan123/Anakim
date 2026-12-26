* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2364 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n13 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n26 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n20 vss ${nmos} ${width}
${prefix}10 n26 n11 n19 vss ${nmos} ${width}
${prefix}11 n15 vref1 n14 vss ${nmos} ${width}
${prefix}12 n13 n26 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n10 vss vss ${nmos} ${width}
${prefix}15 n19 n10 vss vss ${nmos} ${width}
${prefix}16 n26 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n26 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
R19 vdd n25 10k
R20 n12 vss 10k
${prefix}21 n12 n12 n25 vdd ${pmos} ${mir}
${prefix}22 vout2 n13 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}24 n16 n26 n17 vdd ${pmos} ${mir}
${prefix}25 n17 vb4 vin1 vdd ${pmos} ${mir}
${prefix}26 n13 n13 n18 vdd ${pmos} ${mir}
${prefix}27 n18 n26 vin1 vdd ${pmos} ${mir}
${prefix}28 vout2 n16 vss vss ${nmos} ${width}
${prefix}29 vout2 vb3 vss vss ${nmos} ${width}
${prefix}30 n16 n16 vss vss ${nmos} ${width}
${prefix}31 n13 vb3 vss vss ${nmos} ${width}
.ends sky_at_2364
