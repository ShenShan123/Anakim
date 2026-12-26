* Adapted from Analog Circuits SKY130. analogtobi_1729, core. See docs/blocks.md.
.subckt blk_at_1729 vb1 vdd vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n9 n10 n8 vss ${nmos} ${width}
${prefix}4 n7 n11 n8 vss ${nmos} ${width}
${prefix}5 n8 n5 vss vss ${nmos} ${width}
${prefix}6 n16 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n5 vss vss ${nmos} ${width}
${prefix}11 n5 n5 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n5 n6 vdd vdd ${pmos} ${mir}
R14 vdd n15 10k
R15 n6 vss 10k
${prefix}16 n6 n6 n15 vdd ${pmos} ${mir}
Q17 n12 n12 n10 external_pnp
Q18 n13 n13 n14 external_pnp
Q19 vss vss n13 external_pnp
Q20 vss vss n12 external_pnp
R21 vout1 n10 10k
R22 vout1 n11 10k
R23 n11 n14 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1729
