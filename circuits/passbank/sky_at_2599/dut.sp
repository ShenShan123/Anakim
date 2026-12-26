* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2599 vb1 vb2 vb3 vb4 vdd vout1 vref1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n15 n16 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n13 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n9 n11 vb1 vss ${nmos} ${width}
${prefix}14 n11 vb1 vss vss ${nmos} ${width}
${prefix}15 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n14 n15 vout1 vdd ${pmos} ${mir}
${prefix}18 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb4 vdd vdd ${pmos} ${mir}
${prefix}20 n14 vb3 vss vss ${nmos} ${width}
${prefix}21 n11 vb2 n14 vss ${nmos} ${width}
R22 n13 vss 10k
R23 vout1 n13 10k
C24 n15 vss 1p
C25 n11 vout1 1p
.ends sky_at_2599
