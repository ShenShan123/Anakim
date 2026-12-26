* Adapted from Analog Circuits SKY130. analogtobi_0289, core. See docs/blocks.md.
.subckt blk_at_0289 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 ib1 vss ${nmos} ${width}
${prefix}2 ib1 vin1 vdd vdd ${pmos} ${mir}
R3 vdd vout1 10k
.ends blk_at_0289
