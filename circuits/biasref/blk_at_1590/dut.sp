* Adapted from Analog Circuits SKY130. analogtobi_1590, core. See docs/blocks.md.
.subckt blk_at_1590 vb1 vb2 vdd vout1 vss
${prefix}1 n15 n19 n9 n12 ${pmos} ${mir}
${prefix}2 n16 n18 n9 n12 ${pmos} ${mir}
${prefix}3 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n11 vb2 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n13 vdd ${pmos} ${mir}
${prefix}6 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n6 vss vss ${nmos} ${width}
${prefix}9 n15 n6 vss vss ${nmos} ${width}
${prefix}10 n11 n7 n16 vss ${nmos} ${width}
${prefix}11 vout1 n7 n15 vss ${nmos} ${width}
${prefix}12 n7 n7 n6 vss ${nmos} ${width}
${prefix}13 n6 n6 vss vss ${nmos} ${width}
${prefix}14 n7 n8 vdd vdd ${pmos} ${mir}
R15 vdd n17 10k
R16 n8 vss 10k
${prefix}17 n8 n8 n17 vdd ${pmos} ${mir}
Q18 vss vss n10 external_pnp
Q19 vss vss n18 external_pnp
R20 vout1 n18 10k
R21 vout1 n19 10k
R22 n19 n10 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1590
