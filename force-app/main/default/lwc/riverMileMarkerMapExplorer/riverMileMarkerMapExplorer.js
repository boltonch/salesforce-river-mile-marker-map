import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getMarkers from '@salesforce/apex/RiverMileMarkerMapController.getMarkers';
import getWaterways from '@salesforce/apex/RiverMileMarkerMapController.getWaterways';

export default class RiverMileMarkerMapExplorer extends NavigationMixin(LightningElement) {
    waterwayOptions = [];
    selectedWaterwayId;
    selectedWaterwayName;
    startMile = '';
    endMile = '';
    mapMarkers = [];
    markerDetails = new Map();
    selectedMarker;
    totalMatchingCount = 0;
    isTruncated = false;
    isLoading = false;
    errorMessage;
    hasLoadedSelection = false;

    @wire(getWaterways)
    wiredWaterways({ data, error }) {
        if (data) {
            this.waterwayOptions = data.map(option => ({ label: option.label, value: option.value }));
            this.errorMessage = undefined;
        } else if (error) {
            this.errorMessage = this.reduceError(error);
        }
    }

    async handleWaterwayChange(event) {
        this.selectedWaterwayId = event.detail.value;
        this.selectedWaterwayName = this.waterwayOptions.find(option => option.value === this.selectedWaterwayId)?.label;
        this.startMile = '';
        this.endMile = '';
        await this.loadMarkers();
    }

    handleFilterChange(event) {
        this[event.target.name] = event.detail.value;
    }

    async handleApply() {
        await this.loadMarkers();
    }

    async handleClear() {
        this.startMile = '';
        this.endMile = '';
        if (this.selectedWaterwayId) {
            await this.loadMarkers();
        }
    }

    async loadMarkers() {
        if (!this.selectedWaterwayId) {
            this.errorMessage = 'Select a Waterway before loading the map.';
            return;
        }

        this.isLoading = true;
        this.errorMessage = undefined;
        this.selectedMarker = undefined;
        try {
            const response = await getMarkers({
                waterwayId: this.selectedWaterwayId,
                startMile: this.startMile || null,
                endMile: this.endMile || null
            });
            this.markerDetails = new Map();
            this.mapMarkers = response.markers.map(marker => {
                this.markerDetails.set(marker.recordId, marker);
                return {
                    location: { Latitude: marker.latitude, Longitude: marker.longitude },
                    title: marker.displayLabel,
                    description: `<b>${marker.waterwayName}</b><br/>Mile ${marker.mile}<br/>${marker.latitude}, ${marker.longitude}`,
                    value: marker.recordId
                };
            });
            this.totalMatchingCount = response.totalMatchingCount;
            this.isTruncated = response.truncated;
            this.hasLoadedSelection = true;
        } catch (error) {
            this.mapMarkers = [];
            this.markerDetails = new Map();
            this.totalMatchingCount = 0;
            this.isTruncated = false;
            this.hasLoadedSelection = true;
            this.errorMessage = this.reduceError(error);
        } finally {
            this.isLoading = false;
        }
    }

    handleMarkerSelect(event) {
        this.selectedMarker = this.markerDetails.get(event.target.selectedMarkerValue);
    }

    handleViewRecord() {
        if (!this.selectedMarker) {
            return;
        }
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.selectedMarker.recordId,
                objectApiName: 'River_Mile_Marker__c',
                actionName: 'view'
            }
        });
    }

    get hasMarkers() {
        return this.mapMarkers.length > 0;
    }

    get showPrompt() {
        return !this.selectedWaterwayId && !this.isLoading;
    }

    get showEmptyResult() {
        return this.hasLoadedSelection && !this.hasMarkers && !this.isLoading && !this.errorMessage;
    }

    get resultSummary() {
        const shown = Math.min(this.mapMarkers.length, 100);
        return `Showing ${shown} of ${this.totalMatchingCount} matching markers.`;
    }

    get markersTitle() {
        return this.selectedWaterwayName ? `${this.selectedWaterwayName} Mile Markers` : 'River Mile Markers';
    }

    reduceError(error) {
        return error?.body?.message || error?.message || 'The River Mile Markers could not be loaded.';
    }
}
