* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2600 vb1 vb2 vb3 vb4 vdd vout1 vref1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 n16 n17 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n10 n14 n13 vss ${nmos} ${width}
${prefix}5 n13 n8 vss vss ${nmos} ${width}
${prefix}6 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n9 vdd vdd ${pmos} ${mir}
R14 n12 vss 10k
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n9 vb1 n12 vss ${nmos} ${width}
${prefix}17 n15 n16 vout1 vdd ${pmos} ${mir}
${prefix}18 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb4 vdd vdd ${pmos} ${mir}
${prefix}20 n15 vb3 vss vss ${nmos} ${width}
${prefix}21 n11 vb2 n15 vss ${nmos} ${width}
R22 n14 vss 10k
R23 vout1 n14 10k
C24 n16 vss 1p
C25 n11 vout1 1p
.ends sky_at_2600
