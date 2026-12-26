* Adapted from Analog Circuits SKY130. analogtobi_1698, core. See docs/blocks.md.
.subckt blk_at_1698 vdd vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n8 n9 n7 vss ${nmos} ${width}
${prefix}4 n6 n10 n7 vss ${nmos} ${width}
${prefix}5 n7 n4 vss vss ${nmos} ${width}
${prefix}6 n15 n6 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n4 n4 vss vss ${nmos} ${width}
${prefix}11 n4 n5 vdd vdd ${pmos} ${mir}
R12 vdd n14 10k
R13 n5 vss 10k
${prefix}14 n5 n5 n14 vdd ${pmos} ${mir}
Q15 n11 n11 n9 external_pnp
Q16 n12 n12 n13 external_pnp
Q17 vss vss n12 external_pnp
Q18 vss vss n11 external_pnp
R19 vout1 n9 10k
R20 vout1 n10 10k
R21 n10 n13 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1698
