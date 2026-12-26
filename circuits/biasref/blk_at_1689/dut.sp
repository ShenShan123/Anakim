* Adapted from Analog Circuits SKY130. analogtobi_1689, core. See docs/blocks.md.
.subckt blk_at_1689 vb1 vb2 vb3 vdd vout1 vss
${prefix}1 n15 n14 n9 n11 ${pmos} ${mir}
${prefix}2 n16 n12 n9 n11 ${pmos} ${mir}
${prefix}3 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n10 vb3 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n12 vdd ${pmos} ${mir}
${prefix}6 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n16 vb2 vss vss ${nmos} ${width}
${prefix}9 n15 vb2 vss vss ${nmos} ${width}
${prefix}10 n10 n7 n16 vss ${nmos} ${width}
${prefix}11 vout1 n7 n15 vss ${nmos} ${width}
${prefix}12 n20 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 n20 vss ${nmos} ${width}
${prefix}14 n7 n8 vdd vdd ${pmos} ${mir}
R15 vdd n19 10k
R16 n8 vss 10k
${prefix}17 n8 n8 n19 vdd ${pmos} ${mir}
Q18 n16 n16 n12 external_pnp
Q19 n17 n17 n18 external_pnp
Q20 vss vss n17 external_pnp
Q21 vss vss n16 external_pnp
R22 vout1 n12 10k
R23 vout1 n14 10k
R24 n14 n18 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1689
