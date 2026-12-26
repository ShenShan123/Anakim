* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2365 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n14 vb1 n25 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n24 vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n23 vdd ${pmos} ${mir}
${prefix}4 n26 vb1 n22 vdd ${pmos} ${mir}
${prefix}5 n25 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n24 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n22 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 n21 vss ${nmos} ${width}
${prefix}10 n26 n12 n20 vss ${nmos} ${width}
${prefix}11 n16 vref1 n15 vss ${nmos} ${width}
${prefix}12 n14 n26 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n21 n11 vss vss ${nmos} ${width}
${prefix}15 n20 n11 vss vss ${nmos} ${width}
${prefix}16 n26 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n26 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
R19 vb3 vss 10k
${prefix}20 n13 n14 vb3 vss ${nmos} ${width}
${prefix}21 n14 vb3 vss vss ${nmos} ${width}
${prefix}22 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}24 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}26 n17 n26 n18 vdd ${pmos} ${mir}
${prefix}27 n18 vb5 vin1 vdd ${pmos} ${mir}
${prefix}28 n14 n14 n19 vdd ${pmos} ${mir}
${prefix}29 n19 n26 vin1 vdd ${pmos} ${mir}
${prefix}30 vout2 n17 vss vss ${nmos} ${width}
${prefix}31 vout2 vb4 vss vss ${nmos} ${width}
${prefix}32 n17 n17 vss vss ${nmos} ${width}
${prefix}33 n14 vb4 vss vss ${nmos} ${width}
.ends sky_at_2365
