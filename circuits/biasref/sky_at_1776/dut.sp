* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1776 vb1 vb2 vb3 vb4 vdd vout1 vss
${prefix}1 n17 n20 n11 n14 ${pmos} ${mir}
${prefix}2 n18 n8 n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}5 n12 vb3 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 vb2 vss vss ${nmos} ${width}
${prefix}9 n17 vb2 vss vss ${nmos} ${width}
${prefix}10 n13 n9 n18 vss ${nmos} ${width}
${prefix}11 n12 n9 n17 vss ${nmos} ${width}
${prefix}12 n21 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n21 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n20 n12 vdd vdd ${pmos} ${mir}
${prefix}22 n19 n12 vdd vdd ${pmos} ${mir}
R23 n8 n13 10k
R24 vout1 n8 10k
Q25 vss vss n11 external_pnp
Q26 vss vss n19 external_pnp
Q27 vss n19 n20 external_pnp
Q28 vss n11 n13 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1776
