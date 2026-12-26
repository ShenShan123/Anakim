* Adapted from Analog Circuits SKY130. analogtobi_1635, core. See docs/blocks.md.
.subckt blk_at_1635 vb1 vdd vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n11 n12 n10 vss ${nmos} ${width}
${prefix}4 n8 n13 n10 vss ${nmos} ${width}
${prefix}5 n10 n6 vss vss ${nmos} ${width}
${prefix}6 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vss vss ${nmos} ${width}
${prefix}12 n15 n7 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n6 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
R16 n5 vss 10k
R17 vdd n7 10k
${prefix}18 n7 n7 n5 vss ${nmos} ${width}
Q19 vss vss n9 external_pnp
Q20 vss vss n12 external_pnp
R21 vout1 n12 10k
R22 vout1 n13 10k
R23 n13 n9 10k
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1635
