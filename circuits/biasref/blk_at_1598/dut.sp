* Adapted from Analog Circuits SKY130. analogtobi_1598, core. See docs/blocks.md.
.subckt blk_at_1598 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n15 n18 n9 n12 ${pmos} ${mir}
${prefix}2 n16 n17 n9 n12 ${pmos} ${mir}
${prefix}3 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n11 vb3 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n13 vdd ${pmos} ${mir}
${prefix}6 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n16 vb2 vss vss ${nmos} ${width}
${prefix}9 n15 vb2 vss vss ${nmos} ${width}
${prefix}10 n11 n7 n16 vss ${nmos} ${width}
${prefix}11 vout1 n7 n15 vss ${nmos} ${width}
${prefix}12 n19 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 n19 vss ${nmos} ${width}
${prefix}14 n7 n8 vdd vdd ${pmos} ${mir}
R15 n8 vss 10k
${prefix}16 n8 n8 vdd vdd ${pmos} ${mir}
Q17 vss vss n10 external_pnp
Q18 vss vss n17 external_pnp
R19 vout1 n17 10k
R20 vout1 n18 10k
R21 n18 n10 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1598
