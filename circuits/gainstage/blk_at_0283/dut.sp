* Adapted from Analog Circuits SKY130. analogtobi_0283, core. See docs/blocks.md.
.subckt blk_at_0283 ib1 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
C3 vout1 vss 1p
C4 vout2 vss 1p
${prefix}5 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_0283
