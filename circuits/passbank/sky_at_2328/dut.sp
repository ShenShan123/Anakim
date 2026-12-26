* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2328 ib1 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n10 n19 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n11 vss ${nmos} ${width}
${prefix}4 n9 n16 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n19 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
R12 vdd n18 10k
R13 n8 vss 10k
${prefix}14 n8 n8 n18 vdd ${pmos} ${mir}
R15 vout1 vss 10k
R16 n17 vss 10k
R17 n16 vss 10k
R18 vout1 n16 10k
C19 vout1 n17 1p
${prefix}20 n15 n11 vss vss ${nmos} ${width}
${prefix}21 n14 n10 ib1 ib1 ${nmos} ${width}
${prefix}22 vdd n12 n15 vss ${nmos} ${width}
${prefix}23 n11 n11 vss vss ${nmos} ${width}
${prefix}24 vin1 n15 vout1 vout1 ${nmos} ${width}
${prefix}25 vss ib1 n15 vss ${pmos} ${mir}
${prefix}26 n15 n14 vdd vdd ${pmos} ${mir}
${prefix}27 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}28 n11 n10 n12 vdd ${pmos} ${mir}
${prefix}29 n12 vb1 vdd vdd ${pmos} ${mir}
.ends sky_at_2328
