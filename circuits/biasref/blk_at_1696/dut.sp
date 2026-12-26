* Adapted from Analog Circuits SKY130. analogtobi_1696, core. See docs/blocks.md.
.subckt blk_at_1696 vb1 vdd vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n10 n11 n9 vss ${nmos} ${width}
${prefix}4 n8 n12 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n16 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 vb1 vss vss ${nmos} ${width}
${prefix}13 n5 vb1 vss vss ${nmos} ${width}
${prefix}14 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n7 vdd vdd ${pmos} ${mir}
R16 vb1 n5 10k
Q17 n13 n13 n11 external_pnp
Q18 n14 n14 n15 external_pnp
Q19 vss vss n14 external_pnp
Q20 vss vss n13 external_pnp
R21 vout1 n11 10k
R22 vout1 n12 10k
R23 n12 n15 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1696
