* Adapted from Analog Circuits SKY130. analogtobi_1661, core. See docs/blocks.md.
.subckt blk_at_1661 vb1 vb2 vdd vout1 vss
${prefix}1 n14 n10 vss vss ${nmos} ${width}
${prefix}2 n11 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n8 n14 vss ${nmos} ${width}
${prefix}4 vout1 n8 n11 vss ${nmos} ${width}
${prefix}5 n18 n12 n6 vss ${nmos} ${width}
${prefix}6 n13 n13 n6 vss ${nmos} ${width}
${prefix}7 n6 n7 vss vss ${nmos} ${width}
${prefix}8 n10 vb2 n13 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 n9 vss 10k
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
Q17 n15 n15 n12 external_pnp
Q18 n16 n16 n17 external_pnp
Q19 vss vss n16 external_pnp
Q20 vss vss n15 external_pnp
R21 vout1 n12 10k
R22 vout1 n13 10k
R23 n13 n17 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1661
