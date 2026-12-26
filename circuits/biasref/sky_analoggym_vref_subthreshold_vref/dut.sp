* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_analoggym_vref_subthreshold_vref vdd vout1 vss
${prefix}1 n3 n3 vss vss ${nmos} ${width}
${prefix}2 n12 n3 vss vss ${nmos} ${width}
${prefix}3 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n18 n18 n16 vss ${nmos} ${width}
${prefix}6 n16 n16 vss vss ${nmos} ${width}
${prefix}7 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n8 n17 vdd ${pmos} ${mir}
${prefix}9 n15 n6 n17 vdd ${pmos} ${mir}
${prefix}10 n14 n3 vss vss ${nmos} ${width}
${prefix}11 n15 n3 vss vss ${nmos} ${width}
${prefix}12 n13 n18 n14 vss ${nmos} ${width}
${prefix}13 n7 n18 n15 vss ${nmos} ${width}
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n7 n13 vdd vdd ${pmos} ${mir}
C16 vout1 vss 1p
C17 vdd n7 1p
Q18 vss vss n6 external_pnp
${prefix}19 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}20 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}21 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}23 n3 n7 vdd vdd ${pmos} ${mir}
${prefix}24 n10 n10 n5 vss ${nmos} ${width}
${prefix}25 n5 n10 n9 vss ${nmos} ${width}
${prefix}26 n11 n11 vout1 vss ${nmos} ${width}
${prefix}27 vout1 n11 n5 vss ${nmos} ${width}
${prefix}28 vdd n4 vdd vdd ${pmos} ${mir}
${prefix}29 n7 n4 vss vss ${nmos} ${width}
${prefix}30 n4 vout1 vss vss ${nmos} ${width}
R31 n9 vss 10k
R32 n8 n19 10k
R33 n19 n9 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_analoggym_vref_subthreshold_vref
