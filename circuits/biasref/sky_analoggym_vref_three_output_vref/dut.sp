* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_analoggym_vref_three_output_vref vdd vout1 vss
${prefix}1 vout1 vout1 n9 vss ${nmos} ${width}
${prefix}2 n9 vout1 n10 vss ${nmos} ${width}
${prefix}3 n10 vout1 n18 vss ${nmos} ${width}
${prefix}4 n18 vout1 n19 vss ${nmos} ${width}
${prefix}5 n19 n18 n11 vss ${nmos} ${width}
${prefix}6 n11 n18 n7 vss ${nmos} ${width}
${prefix}7 n7 n18 n8 vss ${nmos} ${width}
${prefix}8 n8 n18 vss vss ${nmos} ${width}
${prefix}9 n3 n3 n6 vss ${nmos} ${width}
${prefix}10 n6 n3 vss vss ${nmos} ${width}
${prefix}11 n16 n16 n6 vss ${nmos} ${width}
${prefix}12 n17 n17 vss vss ${nmos} ${width}
${prefix}13 n5 n16 n15 vss ${nmos} ${width}
${prefix}14 n4 n17 n15 vss ${nmos} ${width}
${prefix}15 n15 vout1 n12 vss ${nmos} ${width}
${prefix}16 n12 vout1 n13 vss ${nmos} ${width}
${prefix}17 n13 vout1 vss vss ${nmos} ${width}
${prefix}18 n5 n4 vdd vdd ${pmos} ${mir}
${prefix}19 n4 n4 vdd vdd ${pmos} ${mir}
${prefix}20 vdd n14 vdd vdd ${pmos} ${mir}
${prefix}21 n5 n14 vss vss ${nmos} ${width}
${prefix}22 n14 n19 vss vss ${nmos} ${width}
${prefix}23 n3 n5 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n5 vdd vdd ${pmos} ${mir}
${prefix}25 n17 n5 vdd vdd ${pmos} ${mir}
${prefix}26 vout1 n5 vdd vdd ${pmos} ${mir}
.ends sky_analoggym_vref_three_output_vref
