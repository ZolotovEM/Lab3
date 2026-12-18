CREATE TABLE public.correspondence_types (
    type_code integer NOT NULL,
    type_name character varying(255) NOT NULL,
    packaging character varying(100),
    min_weight numeric(10,2),
    max_weight numeric(10,2),
    min_length numeric(10,2),
    min_width numeric(10,2),
    min_height numeric(10,2),
    max_length numeric(10,2),
    max_width numeric(10,2),
    max_height numeric(10,2),
    CONSTRAINT correspondence_types_pkey PRIMARY KEY (type_code)
);

CREATE TABLE public.correspondence (
    tracking_number character varying(50) NOT NULL,
    type_code integer NOT NULL,
    weight numeric(10,2),
    length numeric(10,2),
    width numeric(10,2),
    height numeric(10,2),
    sender_code character varying(50),
    stamps_amount numeric(10,2),
    CONSTRAINT correspondence_pkey PRIMARY KEY (tracking_number),
    CONSTRAINT fk_correspondence_type FOREIGN KEY (type_code)
        REFERENCES public.correspondence_types(type_code)
        ON UPDATE CASCADE ON DELETE RESTRICT
);
