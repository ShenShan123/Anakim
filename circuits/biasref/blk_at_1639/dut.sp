* Adapted from Analog Circuits SKY130. analogtobi_1639, core. See docs/blocks.md.
.subckt blk_at_1639 vb1 vdd vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n10 n12 n9 vss ${nmos} ${width}
${prefix}4 n7 n13 n9 vss ${nmos} ${width}
${prefix}5 n9 n5 vss vss ${nmos} ${width}
${prefix}6 n14 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n5 vss vss ${nmos} ${width}
${prefix}11 n5 n5 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n5 n6 vdd vdd ${pmos} ${mir}
R14 vdd n11 10k
R15 n6 vss 10k
${prefix}16 n6 n6 n11 vdd ${pmos} ${mir}
Q17 vss vss n8 external_pnp
Q18 vss vss n12 external_pnp
R19 vout1 n12 10k
R20 vout1 n13 10k
R21 n13 n8 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1639
