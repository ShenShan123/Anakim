* Adapted from Analog Circuits SKY130. analogtobi_1581, core. See docs/blocks.md.
.subckt blk_at_1581 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n14 n10 vss vss ${nmos} ${width}
${prefix}2 n12 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n8 n14 vss ${nmos} ${width}
${prefix}4 vout1 n8 n12 vss ${nmos} ${width}
${prefix}5 n15 n17 n7 vss ${nmos} ${width}
${prefix}6 n13 n18 n7 vss ${nmos} ${width}
${prefix}7 n7 vb2 vss vss ${nmos} ${width}
${prefix}8 n10 vb3 n13 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}10 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n19 n8 vss vss ${nmos} ${width}
${prefix}13 n8 n8 n19 vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 vdd n16 10k
R16 n9 vss 10k
${prefix}17 n9 n9 n16 vdd ${pmos} ${mir}
Q18 vss vss n11 external_pnp
Q19 vss vss n17 external_pnp
R20 vout1 n17 10k
R21 vout1 n18 10k
R22 n18 n11 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1581
