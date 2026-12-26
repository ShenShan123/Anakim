* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2325 ib1 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n11 n19 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n17 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n19 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n9 vdd vdd ${pmos} ${mir}
R16 vout1 vss 10k
R17 n18 vss 10k
R18 n17 vss 10k
R19 vout1 n17 10k
C20 vout1 n18 1p
${prefix}21 n16 n12 vss vss ${nmos} ${width}
${prefix}22 n15 n11 ib1 ib1 ${nmos} ${width}
${prefix}23 vdd n13 n16 vss ${nmos} ${width}
${prefix}24 n12 n12 vss vss ${nmos} ${width}
${prefix}25 vin1 n16 vout1 vout1 ${nmos} ${width}
${prefix}26 vss ib1 n16 vss ${pmos} ${mir}
${prefix}27 n16 n15 vdd vdd ${pmos} ${mir}
${prefix}28 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}29 n12 n11 n13 vdd ${pmos} ${mir}
${prefix}30 n13 vb2 vdd vdd ${pmos} ${mir}
.ends sky_at_2325
