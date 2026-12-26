* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0629 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n9 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n7 n8 vdd ${pmos} ${mir}
${prefix}5 n18 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 n19 ib1 vdd vdd ${pmos} ${mir}
${prefix}7 ib1 ib1 n18 vdd ${pmos} ${mir}
${prefix}8 n13 ib1 n19 vdd ${pmos} ${mir}
${prefix}9 n22 ib1 vdd vdd ${pmos} ${mir}
${prefix}10 n17 ib1 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n7 n16 vdd ${pmos} ${mir}
${prefix}12 n16 ib1 n17 vdd ${pmos} ${mir}
${prefix}13 n15 ib1 n22 vdd ${pmos} ${mir}
${prefix}14 vout1 n10 vss vss ${nmos} ${width}
${prefix}15 n9 n9 n23 vss ${nmos} ${width}
${prefix}16 n23 n23 vss vss ${nmos} ${width}
${prefix}17 n16 n9 n10 vss ${nmos} ${width}
${prefix}18 n7 n6 vss vss ${nmos} ${width}
${prefix}19 n12 n15 vss vss ${nmos} ${width}
${prefix}20 n11 n15 vss vss ${nmos} ${width}
${prefix}21 n15 n15 n11 vss ${nmos} ${width}
${prefix}22 n10 n15 n12 vss ${nmos} ${width}
${prefix}23 n17 vin1 n14 vss ${nmos} ${width}
${prefix}24 ib1 vin2 n14 vss ${nmos} ${width}
${prefix}25 n21 n6 vss vss ${nmos} ${width}
${prefix}26 n6 n13 n20 vss ${nmos} ${width}
${prefix}27 n14 n13 n21 vss ${nmos} ${width}
${prefix}28 n20 n6 vss vss ${nmos} ${width}
C29 vout1 n10 1p
C30 n16 vout1 1p
R31 n13 n6 10k
.ends sky_at_0629
