* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2938 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n8 vss n17 vss ${nmos} ${width}
${prefix}3 n12 n16 n17 vss ${nmos} ${width}
${prefix}4 n17 n13 vss vss ${nmos} ${width}
${prefix}5 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n10 vb1 vss ${nmos} ${width}
${prefix}12 n11 n7 n9 vss ${nmos} ${width}
${prefix}13 n10 n10 n9 vss ${nmos} ${width}
${prefix}14 n7 n7 n11 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n14 n11 vss vss ${nmos} ${width}
${prefix}17 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}18 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}19 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}22 n15 vclk2 n16 vss ${nmos} ${width}
C23 n16 vout1 1p
C24 n15 vss 1p
.ends sky_at_2938
