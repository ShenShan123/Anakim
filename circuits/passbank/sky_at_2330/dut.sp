* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2330 ib1 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n11 n20 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n13 vss ${nmos} ${width}
${prefix}4 n10 n18 n13 vss ${nmos} ${width}
${prefix}5 n13 n8 vss vss ${nmos} ${width}
${prefix}6 n20 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n9 vdd vdd ${pmos} ${mir}
R14 n12 vss 10k
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n9 vb1 n12 vss ${nmos} ${width}
R17 vout1 vss 10k
R18 n19 vss 10k
R19 n18 vss 10k
R20 vout1 n18 10k
C21 vout1 n19 1p
${prefix}22 n17 n13 vss vss ${nmos} ${width}
${prefix}23 n16 n11 ib1 ib1 ${nmos} ${width}
${prefix}24 vdd n14 n17 vss ${nmos} ${width}
${prefix}25 n13 n13 vss vss ${nmos} ${width}
${prefix}26 vin1 n17 vout1 vout1 ${nmos} ${width}
${prefix}27 vss ib1 n17 vss ${pmos} ${mir}
${prefix}28 n17 n16 vdd vdd ${pmos} ${mir}
${prefix}29 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}30 n13 n11 n14 vdd ${pmos} ${mir}
${prefix}31 n14 vb2 vdd vdd ${pmos} ${mir}
.ends sky_at_2330
