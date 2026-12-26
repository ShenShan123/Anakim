* Adapted from Analog Circuits SKY130. analogtobi_0724, core. See docs/blocks.md.
.subckt blk_at_0724 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 vss vin1 n10 vdd ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n13 n11 vdd ${pmos} ${mir}
${prefix}7 vout1 ib1 n9 vss ${nmos} ${width}
${prefix}8 n9 ib2 vss vss ${nmos} ${width}
${prefix}9 n8 ib1 n12 vss ${nmos} ${width}
${prefix}10 n12 ib2 vss vss ${nmos} ${width}
${prefix}11 ib1 ib1 vss vss ${nmos} ${width}
${prefix}12 ib2 ib1 n6 vss ${nmos} ${width}
${prefix}13 n6 ib2 vss vss ${nmos} ${width}
${prefix}14 n13 ib1 n7 vss ${nmos} ${width}
${prefix}15 n7 ib2 vss vss ${nmos} ${width}
C16 vout1 vss 1p
.ends blk_at_0724
