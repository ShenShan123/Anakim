* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2362 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n15 vb1 n26 vdd ${pmos} ${mir}
${prefix}2 n17 vb1 n25 vdd ${pmos} ${mir}
${prefix}3 n12 vb1 n24 vdd ${pmos} ${mir}
${prefix}4 n27 vb1 n23 vdd ${pmos} ${mir}
${prefix}5 n26 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n25 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n13 n22 vss ${nmos} ${width}
${prefix}10 n27 n13 n21 vss ${nmos} ${width}
${prefix}11 n17 vref1 n16 vss ${nmos} ${width}
${prefix}12 n15 n27 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n22 n12 vss vss ${nmos} ${width}
${prefix}15 n21 n12 vss vss ${nmos} ${width}
${prefix}16 n27 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n27 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 n11 vb3 vss vss ${nmos} ${width}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n14 vdd vdd ${pmos} ${mir}
R23 vb3 n11 10k
${prefix}24 vout2 n15 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}26 n18 n27 n19 vdd ${pmos} ${mir}
${prefix}27 n19 vb5 vin1 vdd ${pmos} ${mir}
${prefix}28 n15 n15 n20 vdd ${pmos} ${mir}
${prefix}29 n20 n27 vin1 vdd ${pmos} ${mir}
${prefix}30 vout2 n18 vss vss ${nmos} ${width}
${prefix}31 vout2 vb4 vss vss ${nmos} ${width}
${prefix}32 n18 n18 vss vss ${nmos} ${width}
${prefix}33 n15 vb4 vss vss ${nmos} ${width}
.ends sky_at_2362
