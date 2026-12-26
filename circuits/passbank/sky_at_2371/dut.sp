* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2371 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n28 vb1 n14 vdd ${pmos} ${mir}
${prefix}4 n12 vb1 n13 vdd ${pmos} ${mir}
${prefix}5 n17 n28 n19 n23 ${pmos} ${mir}
${prefix}6 n20 vref1 n19 n23 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n17 vss vss ${nmos} ${width}
${prefix}9 n26 n20 vss vss ${nmos} ${width}
${prefix}10 n27 n17 vss vss ${nmos} ${width}
${prefix}11 n22 n20 vss vss ${nmos} ${width}
${prefix}12 n28 n15 n25 vss ${nmos} ${width}
${prefix}13 n12 n15 n26 vss ${nmos} ${width}
${prefix}14 n17 n15 n27 vss ${nmos} ${width}
${prefix}15 n20 n15 n22 vss ${nmos} ${width}
${prefix}16 n28 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n28 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n16 vb3 vss vss ${nmos} ${width}
${prefix}20 n11 vb3 vss vss ${nmos} ${width}
${prefix}21 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n16 vdd vdd ${pmos} ${mir}
R23 vb3 n11 10k
${prefix}24 vout2 n18 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}26 n21 n28 n24 vdd ${pmos} ${mir}
${prefix}27 n24 vb5 vin1 vdd ${pmos} ${mir}
${prefix}28 n18 n18 n25 vdd ${pmos} ${mir}
${prefix}29 n25 n28 vin1 vdd ${pmos} ${mir}
${prefix}30 vout2 n21 vss vss ${nmos} ${width}
${prefix}31 vout2 vb4 vss vss ${nmos} ${width}
${prefix}32 n21 n21 vss vss ${nmos} ${width}
${prefix}33 n18 vb4 vss vss ${nmos} ${width}
.ends sky_at_2371
