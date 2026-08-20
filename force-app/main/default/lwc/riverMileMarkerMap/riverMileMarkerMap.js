import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import DATA_QUALITY_STATUS_FIELD from '@salesforce/schema/River_Mile_Marker__c.Data_Quality_Status__c';
import DISPLAY_LABEL_FIELD from '@salesforce/schema/River_Mile_Marker__c.Display_Label__c';
import MILE_FIELD from '@salesforce/schema/River_Mile_Marker__c.Mile__c';
import SOURCE_LATITUDE_FIELD from '@salesforce/schema/River_Mile_Marker__c.Source_Latitude__c';
import SOURCE_LONGITUDE_FIELD from '@salesforce/schema/River_Mile_Marker__c.Source_Longitude__c';
import SOURCE_RIVER_FIELD from '@salesforce/schema/River_Mile_Marker__c.Source_River_Name__c';

const FIELDS = [
    DATA_QUALITY_STATUS_FIELD,
    DISPLAY_LABEL_FIELD,
    MILE_FIELD,
    SOURCE_LATITUDE_FIELD,
    SOURCE_LONGITUDE_FIELD,
    SOURCE_RIVER_FIELD
];

export default class RiverMileMarkerMap extends LightningElement {
    @api recordId;
    markerRecord;
    errorMessage;
    isLoaded = false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredMarker({ data, error }) {
        this.isLoaded = true;
        if (data) {
            this.markerRecord = data;
            this.errorMessage = undefined;
        } else if (error) {
            this.markerRecord = undefined;
            this.errorMessage = error.body?.message || 'The marker location could not be loaded.';
        }
    }

    get latitude() {
        const value = getFieldValue(this.markerRecord, SOURCE_LATITUDE_FIELD);
        return value === null || value === undefined || value === '' ? null : Number(value);
    }

    get longitude() {
        const value = getFieldValue(this.markerRecord, SOURCE_LONGITUDE_FIELD);
        return value === null || value === undefined || value === '' ? null : Number(value);
    }

    get hasLocation() {
        return getFieldValue(this.markerRecord, DATA_QUALITY_STATUS_FIELD) === 'Valid'
            && Number.isFinite(this.latitude)
            && Number.isFinite(this.longitude);
    }

    get mapCenter() {
        return this.hasLocation
            ? { location: { Latitude: this.latitude, Longitude: this.longitude } }
            : undefined;
    }

    get mapMarkers() {
        if (!this.hasLocation) {
            return [];
        }

        const title = getFieldValue(this.markerRecord, DISPLAY_LABEL_FIELD);
        const mile = getFieldValue(this.markerRecord, MILE_FIELD);
        const sourceRiver = getFieldValue(this.markerRecord, SOURCE_RIVER_FIELD);
        return [{
            location: { Latitude: this.latitude, Longitude: this.longitude },
            title,
            description: `<b>Mile ${mile}</b><br/>Source waterway: ${sourceRiver}<br/>${this.latitude}, ${this.longitude}`,
            value: this.recordId
        }];
    }
}
