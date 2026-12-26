* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0931 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n23 n23 n10 vdd ${pmos} ${mir}
${prefix}2 n10 n23 n9 vdd ${pmos} ${mir}
${prefix}3 n12 n10 n17 vdd ${pmos} ${mir}
${prefix}4 n7 n10 n19 vdd ${pmos} ${mir}
${prefix}5 n9 n10 n20 vdd ${pmos} ${mir}
${prefix}6 n17 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n9 vdd vdd ${pmos} ${mir}
${prefix}9 vout2 n10 n16 vdd ${pmos} ${mir}
${prefix}10 vout1 n10 n14 vdd ${pmos} ${mir}
${prefix}11 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n12 vss vss ${nmos} ${width}
${prefix}14 n8 n11 n18 vss ${nmos} ${width}
${prefix}15 n11 n7 n8 vss ${nmos} ${width}
${prefix}16 n18 n8 vss vss ${nmos} ${width}
${prefix}17 n7 n7 n11 vss ${nmos} ${width}
${prefix}18 n15 n8 vss vss ${nmos} ${width}
${prefix}19 n13 vcm1 vss vss ${nmos} ${width}
${prefix}20 n21 n8 vss vss ${nmos} ${width}
${prefix}21 n22 n8 vss vss ${nmos} ${width}
${prefix}22 n16 vin2 n15 vss ${nmos} ${width}
${prefix}23 n14 vin1 n13 vss ${nmos} ${width}
${prefix}24 vout2 n11 n21 vss ${nmos} ${width}
${prefix}25 vout1 n11 n22 vss ${nmos} ${width}
R26 n23 vss 10k
.ends sky_at_0931
