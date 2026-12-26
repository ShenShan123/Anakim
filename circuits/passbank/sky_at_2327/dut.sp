* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2327 ib1 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n10 n18 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n11 vss ${nmos} ${width}
${prefix}4 n9 n16 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n18 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
R12 n8 vss 10k
${prefix}13 n8 n8 vdd vdd ${pmos} ${mir}
R14 vout1 vss 10k
R15 n17 vss 10k
R16 n16 vss 10k
R17 vout1 n16 10k
C18 vout1 n17 1p
${prefix}19 n15 n11 vss vss ${nmos} ${width}
${prefix}20 n14 n10 ib1 ib1 ${nmos} ${width}
${prefix}21 vdd n12 n15 vss ${nmos} ${width}
${prefix}22 n11 n11 vss vss ${nmos} ${width}
${prefix}23 vin1 n15 vout1 vout1 ${nmos} ${width}
${prefix}24 vss ib1 n15 vss ${pmos} ${mir}
${prefix}25 n15 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}27 n11 n10 n12 vdd ${pmos} ${mir}
${prefix}28 n12 vb1 vdd vdd ${pmos} ${mir}
.ends sky_at_2327
