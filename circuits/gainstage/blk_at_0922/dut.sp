* Adapted from Analog Circuits SKY130. analogtobi_0922, core. See docs/blocks.md.
.subckt blk_at_0922 ib1 ib2 ib3 vb1 vb2 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 n16 n13 n15 vdd ${pmos} ${mir}
${prefix}3 n14 ib3 n15 vdd ${pmos} ${mir}
${prefix}4 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}5 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n13 vcm1 ib3 vss ${nmos} ${width}
${prefix}7 vdd vout2 ib2 vss ${nmos} ${width}
${prefix}8 vdd vout1 ib1 vss ${nmos} ${width}
${prefix}9 n16 n16 vss vss ${nmos} ${width}
${prefix}10 n14 n14 vss vss ${nmos} ${width}
${prefix}11 n12 n14 vss vss ${nmos} ${width}
${prefix}12 vout2 vin2 n12 vss ${nmos} ${width}
${prefix}13 vout1 vin1 n12 vss ${nmos} ${width}
R14 n13 vdd 10k
R15 vdd n13 10k
.ends blk_at_0922
